function pad(value) {
  return String(value).padStart(2, '0')
}

/**
 * 兼容后端可能返回的秒级时间戳、毫秒级时间戳和日期字符串。
 * Java Date 通常是 13 位毫秒值，部分 JSON 转换器会返回 10 位秒值。
 */
function parseDate(value) {
  if (value === null || value === undefined || value === '') return null
  if (value instanceof Date) return isNaN(value.getTime()) ? null : value

  if (typeof value === 'number' || /^\d{10,13}$/.test(String(value))) {
    let timestamp = Number(value)
    if (!Number.isFinite(timestamp)) return null
    if (Math.abs(timestamp) < 100000000000) timestamp *= 1000
    const date = new Date(timestamp)
    return isNaN(date.getTime()) ? null : date
  }

  const text = String(value).trim()
  const dateOnly = text.match(/^(\d{4})-(\d{2})-(\d{2})$/)
  if (dateOnly) {
    const date = new Date(Number(dateOnly[1]), Number(dateOnly[2]) - 1, Number(dateOnly[3]))
    return isNaN(date.getTime()) ? null : date
  }

  const date = new Date(text.replace(' ', 'T'))
  return isNaN(date.getTime()) ? null : date
}

function formatDate(value) {
  const date = parseDate(value)
  if (!date) return ''
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`
}

function formatDateTime(value) {
  const date = parseDate(value)
  if (!date) return ''
  return `${formatDate(date)} ${pad(date.getHours())}:${pad(date.getMinutes())}`
}

function formatFields(item, fields, withTime) {
  const result = Object.assign({}, item)
  fields.forEach(field => {
    if (result[field] !== null && result[field] !== undefined && result[field] !== '') {
      result[field] = withTime === false ? formatDate(result[field]) : formatDateTime(result[field])
    }
  })
  return result
}

module.exports = { parseDate, formatDate, formatDateTime, formatFields }
