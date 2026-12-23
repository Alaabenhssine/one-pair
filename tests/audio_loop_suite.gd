extends SceneTree
var failures=[]
var checks=0
func check(ok: bool,message: String):
	checks+=1
	if not ok:failures.append(message)
	print("PASS: " if ok else "FAIL: ",message)
func _initialize():call_deferred("run")
func run():
	var game=load("res://scripts/game.gd").new()
	var stream=game.make_tone([261.63,329.63,392.0,329.63,293.66,349.23,440.0,349.23],8,0.11,true)
	var sample_count=stream.data.size()/2
	# Godot 4.6 may decode loop_end itself. It must be a valid PCM index.
	var bounded=stream.loop_begin>=0 and stream.loop_begin<stream.loop_end and stream.loop_end<sample_count
	check(bounded,"Music loop endpoint stays inside the allocated PCM samples")
	check(is_equal_approx(stream.get_length(),8.0),"Music retains its eight-second duration")
	if bounded:
		var playback=stream.instantiate_playback();playback.start()
		var peak=0.0;var valid=true
		# Exercise real WAV decoding/resampling across multiple loop boundaries.
		for block in range(400):
			var frames=playback.mix_audio(1.0,4096)
			if frames.size()!=4096:valid=false
			for frame in frames:
				if not is_finite(frame.x) or not is_finite(frame.y) or absf(frame.x)>0.12 or absf(frame.y)>0.12:valid=false
				peak=maxf(peak,absf(frame.x))
		check(valid and peak>0.01,"Repeated music loops decode audible samples without invalid values or spikes")
		check(playback.is_playing(),"Music remains playing after multiple complete loops")
		playback.stop()
	for note in [[600.0],[880.0,1174.66],[440.0,587.33,783.99],[261.63,523.25,783.99],[659.25,880.0,1318.5],[220.0,174.0],[523.25,659.25,783.99,1046.5]]:
		var effect=game.make_tone(note,0.2,0.08)
		var playback=effect.instantiate_playback();playback.start()
		for block in range(16):playback.mix_audio(1.0,4096)
		check(not playback.is_playing(),"One-shot effect finishes without looping: "+str(note))
	game.free()
	print("AUDIO RESULT ",checks-failures.size(),"/",checks)
	quit(0 if failures.is_empty() else 1)
