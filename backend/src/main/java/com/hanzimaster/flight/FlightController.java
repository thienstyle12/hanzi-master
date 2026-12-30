package com.hanzimaster.flight;

import com.hanzimaster.common.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;
import org.springframework.http.MediaType;

import java.io.IOException;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

@RestController
@RequestMapping("/api/v1/games/flight")
@RequiredArgsConstructor
public class FlightController {
    private final FlightService service;
    private record Channel(String code, long startsAt, UUID seat) {}
    private final Map<Channel, SseEmitter> feeds = new ConcurrentHashMap<>();

    @PostMapping("/enter")
    public ApiResponse<FlightService.Snapshot> enter(Authentication auth, @RequestBody FlightService.Entry entry) {
        return ApiResponse.ok(service.enter(auth.getName(), entry));
    }

    @PostMapping("/sync")
    public ApiResponse<FlightService.Snapshot> sync(Authentication auth, @RequestBody FlightService.State state) {
        var room = service.sync(auth.getName(), state);
        if (room.capacity() > 1 && room.paid()) {
            var me = room.players().stream().filter(FlightService.Pilot::self).findFirst().orElseThrow();
            // Only public motion data leaves this request, never a seat token or email.
            var motion = new FlightService.Pilot(me.number(), me.name(), me.y(), me.score(), me.out(), false,
                    me.tick(), state.taps() != null && state.taps().contains(me.tick()) ? -.5 : me.speed());
            feeds.forEach((channel, emitter) -> {
                if (channel.startsAt != room.startsAt() || !channel.code.equals(room.code())
                        || channel.seat.equals(room.seat())) return;
                try {
                    emitter.send(motion);
                } catch (IOException | IllegalStateException disconnected) {
                    feeds.remove(channel, emitter);
                }
            });
        }
        if (!room.result().isEmpty()) closeStreams(room.code());
        return ApiResponse.ok(room);
    }

    private void closeStreams(String code) {
        feeds.forEach((channel, stream) -> {
            if (channel.code.equals(code) && feeds.remove(channel, stream)) stream.complete();
        });
    }

    record Leave(String code, UUID seat) {}

    @PostMapping(value = "/watch", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter watch(Authentication auth, @RequestBody Leave request) throws IOException {
        long start = service.watch(auth.getName(), request.code, request.seat);
        var channel = new Channel(request.code, start, request.seat);
        var stream = new SseEmitter(270000L);
        Runnable remove = () -> feeds.remove(channel, stream);
        stream.onCompletion(remove);
        stream.onTimeout(remove);
        stream.onError(e -> remove.run());
        var old = feeds.put(channel, stream);
        if (old != null) old.complete();
        stream.send(SseEmitter.event().comment("ready"));
        return stream;
    }

    @PostMapping("/leave")
    public ApiResponse<Boolean> leave(Authentication auth, @RequestBody Leave request) {
        service.leave(auth.getName(), request.code, request.seat);
        feeds.forEach((channel, stream) -> {
            if (channel.seat.equals(request.seat) && feeds.remove(channel, stream)) stream.complete();
        });
        return ApiResponse.ok(true);
    }
}
