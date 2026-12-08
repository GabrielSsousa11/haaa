class_name ForecastJobManager
extends Node
## Runs WORLD FORECAST jobs without blocking the interface (8.10). Jobs are
## advanced cooperatively on the main thread, a few milliseconds per frame,
## one simulated month at a time: no thread touches the scene tree or shared
## data, results are deterministic and a job can be cancelled at any moment
## without changing the match. At most MAX_RUNNING jobs advance at once; the
## rest wait in a queue. Finished results are cached by ForecastEngine.

signal job_progress(job_id: int, fraction: float)
signal job_finished(job_id: int, result: ForecastResult)
signal job_cancelled(job_id: int)

const MAX_RUNNING := 1
const MAX_QUEUED := 4
const FRAME_BUDGET_USEC := 6000

var _jobs: Dictionary = {}     # id -> job
var _order: Array = []
var _next := 1


func submit(w: WorldState, request: Dictionary) -> int:
	while _order.size() >= MAX_QUEUED + MAX_RUNNING:
		cancel(int(_order[0]))
	var job := ForecastEngine.plan(w, request)
	var id := _next
	_next += 1
	_jobs[id] = job
	_order.append(id)
	if job["status"] == "done":
		# Cached: report on the next frame so callers can connect first.
		call_deferred("_emit_done", id)
	return id


func _emit_done(id: int) -> void:
	if not _jobs.has(id):
		return
	var job: Dictionary = _jobs[id]
	_jobs.erase(id)
	_order.erase(id)
	job_progress.emit(id, 1.0)
	job_finished.emit(id, job["result"])
	DomainEvents.emit_ui("forecast_completed", {"job": id})


func cancel(id: int) -> void:
	if _jobs.has(id):
		ForecastEngine.cancel(_jobs[id])
		_jobs.erase(id)
		_order.erase(id)
		job_cancelled.emit(id)


func cancel_all() -> void:
	for id in _order.duplicate():
		cancel(int(id))


func is_running(id: int) -> bool:
	return _jobs.has(id)


func progress(id: int) -> float:
	return ForecastEngine.progress(_jobs[id]) if _jobs.has(id) else 1.0


func _process(_delta: float) -> void:
	var running := 0
	for id in _order.duplicate():
		if running >= MAX_RUNNING:
			break
		var job: Dictionary = _jobs.get(id, {})
		if job.is_empty() or job["status"] != "running":
			continue
		running += 1
		var done := ForecastEngine.step(job, FRAME_BUDGET_USEC)
		job_progress.emit(int(id), ForecastEngine.progress(job))
		if done:
			_emit_done(int(id))
