extends Node2D

# Short, quiet synthesized cues. No external audio dependencies.
var sounds := {}
var particles := []
var muted := false

func _ready():
	z_index = 3
	for cue in [["jump",330,610,0.09],["land",130,50,0.08],["blast",520,90,0.18],["throw",680,420,0.06]]:
		var sound = AudioStreamPlayer.new()
		var wave = AudioStreamWAV.new()
		wave.mix_rate = 22050
		wave.format = AudioStreamWAV.FORMAT_16_BITS
		var data = PackedByteArray()
		var count = int(wave.mix_rate * cue[3])
		data.resize(count * 2)
		var phase = 0.0
		for i in count:
			var t = float(i) / count
			phase += TAU * lerpf(cue[1], cue[2], t) / wave.mix_rate
			var envelope = minf(1.0,t*20) * (1-t)*(1-t)
			data.encode_s16(i*2, int(6500 * envelope * sin(phase)))
		wave.data = data
		sound.stream = wave
		add_child(sound)
		sounds[cue[0]] = sound

func emit(cue: String, origin: Vector2):
	if not muted and DisplayServer.get_name() != "headless":
		sounds[cue].play()
	if cue == "throw":
		return
	var splash = cue == "blast"
	for i in (10 if splash else 5):
		var speed = Vector2((i%5-2)*19, -24-(i*13)%36)
		particles.append([origin, speed * (1.6 if splash else 1.0), 0.28, Color("7cf0cd") if splash else Color("f5e5aa")])

func _process(delta):
	if particles.is_empty():
		return
	for i in range(particles.size()-1,-1,-1):
		var p = particles[i]
		p[0] += p[1]*delta
		p[1].y += 340*delta
		p[2] -= delta
		if p[2] <= 0:
			particles.remove_at(i)
	queue_redraw()

func _draw():
	for p in particles:
		draw_rect(Rect2(to_local(p[0]).round(), Vector2.ONE*(2 if p[2]>0.13 else 1)),p[3])
