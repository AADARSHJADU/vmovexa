function timeMinutes(value) {
  const match = typeof value === 'string' && value.match(/^(\d{2}):(\d{2})(?::\d{2})?$/);
  if (!match) return null;
  const hours = Number(match[1]);
  const minutes = Number(match[2]);
  return hours < 24 && minutes < 60 ? hours * 60 + minutes : null;
}

export function slotOverlapsHour(startTime, endTime, hour) {
  const start = timeMinutes(startTime);
  const end = timeMinutes(endTime);
  if (start === null || end === null || start === end) return false;
  const hourStart = hour * 60;
  const hourEnd = hourStart + 60;
  return end > start
    ? start < hourEnd && end > hourStart
    : start < hourEnd || end > hourStart;
}

/** Format a 24-hour time string (HH:MM or HH:MM:SS) as 12-hour AM/PM text. */
export function formatTime12h(timeStr) {
  if (!timeStr) return '—';
  const raw = String(timeStr).trim();
  if (/am|pm/i.test(raw)) return raw;
  const match = raw.match(/^(\d{1,2}):(\d{2})(?::\d{2})?$/);
  if (!match) return raw;
  const hours = Number(match[1]);
  const minutes = match[2];
  if (Number.isNaN(hours) || hours > 23 || Number(minutes) > 59) return raw;
  const period = hours >= 12 ? 'PM' : 'AM';
  const hours12 = hours % 12 || 12;
  return `${hours12}:${minutes} ${period}`;
}
