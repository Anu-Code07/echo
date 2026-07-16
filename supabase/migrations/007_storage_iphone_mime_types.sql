-- Allow common iPhone camera formats in echo-posts bucket
update storage.buckets
set allowed_mime_types = array[
  'image/jpeg',
  'image/png',
  'image/webp',
  'image/heic',
  'image/heif',
  'video/mp4',
  'video/quicktime',
  'audio/mp4',
  'audio/m4a',
  'audio/aac',
  'audio/mpeg'
]
where id = 'echo-posts';
