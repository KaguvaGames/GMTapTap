if (done) exit;
if (step_index >= array_length(steps))
{
    done = true;
    log("RESULT " + string(passed) + " passed, " + string(failed) + " failed, " + string(skipped) + " skipped in "
        + string((current_time - started_at) / 1000) + " s on " + platform);
    if (platform == "Windows" || platform == "macOS" || platform == "Linux") game_end();
    exit;
}
if (steps[step_index]())
{
    step_index++;
    step_frames = 0;
}
else step_frames++;
