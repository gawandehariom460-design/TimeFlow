const taskFromRow = (row) => ({
  id: row.id,
  title: row.title,
  category: row.category || 'Personal',
  priority: row.priority || 'Medium',
  time: row.start_time || '09:00',
  duration: row.estimated_minutes || 30,
  date: row.scheduled_date,
  done: row.status === 'Completed',
});

const goalFromRow = (row) => ({
  id: row.id,
  title: row.title,
  detail: row.detail || '',
  progress: row.progress || 0,
  color: row.color || '#6875e8',
});

const eventFromRow = (row) => ({
  id: row.id,
  title: row.title,
  category: row.category || 'Personal',
  time: row.start_time || '09:00',
  duration: row.duration_minutes || 30,
  date: row.scheduled_date,
});

function throwIfError(result) {
  if (result.error) throw result.error;
  return result.data;
}

export async function loadWorkspace(client, userId) {
  const [tasksResult, goalsResult, eventsResult] = await Promise.all([
    client.from('tasks').select('id,title,category,priority,start_time,estimated_minutes,scheduled_date,status').eq('user_id', userId).order('scheduled_date'),
    client.from('goals').select('id,title,detail,progress,color').eq('user_id', userId).order('created_at', { ascending: false }),
    client.from('calendar_events').select('id,title,category,start_time,duration_minutes,scheduled_date').eq('user_id', userId).order('scheduled_date'),
  ]);

  return {
    tasks: throwIfError(tasksResult).map(taskFromRow),
    goals: throwIfError(goalsResult).map(goalFromRow),
    events: throwIfError(eventsResult).map(eventFromRow),
  };
}

export async function saveTask(client, userId, task) {
  const row = {
    id: task.id,
    user_id: userId,
    title: task.title.trim(),
    category: task.category || 'Personal',
    priority: task.priority || 'Medium',
    start_time: task.time || null,
    estimated_minutes: Math.max(1, Math.min(1440, Number(task.duration) || 30)),
    scheduled_date: task.date || null,
    status: task.done ? 'Completed' : 'Pending',
    completed_at: task.done ? new Date().toISOString() : null,
  };
  const result = await client.from('tasks').upsert(row).select('id,title,category,priority,start_time,estimated_minutes,scheduled_date,status').single();
  return taskFromRow(throwIfError(result));
}

export async function removeTask(client, userId, taskId) {
  throwIfError(await client.from('tasks').delete().eq('id', taskId).eq('user_id', userId));
}

export async function createGoal(client, userId, goal) {
  const result = await client.from('goals').insert({
    user_id: userId,
    title: goal.title.trim(),
    detail: goal.detail || '',
    progress: 0,
    color: goal.color,
  }).select('id,title,detail,progress,color').single();
  return goalFromRow(throwIfError(result));
}

export async function updateGoal(client, userId, goal) {
  const result = await client.from('goals').update({ progress: Math.max(0, Math.min(100, goal.progress)) })
    .eq('id', goal.id).eq('user_id', userId)
    .select('id,title,detail,progress,color').single();
  return goalFromRow(throwIfError(result));
}

export async function removeGoal(client, userId, goalId) {
  throwIfError(await client.from('goals').delete().eq('id', goalId).eq('user_id', userId));
}

export async function removeCalendarEvent(client, userId, eventId) {
  throwIfError(await client.from('calendar_events').delete().eq('id', eventId).eq('user_id', userId));
}

