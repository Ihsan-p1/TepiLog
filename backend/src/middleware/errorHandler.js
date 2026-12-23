const errorHandler = (err, req, res, next) => {
  console.error('Error:', err.message);
  console.error('Stack:', err.stack);

  if (err.name === 'ValidationError' || err.name === 'MulterError') {
    return res.status(400).json({ error: err.message });
  }

  if (err.code === 'P2002') {
    // Prisma unique constraint violation
    const field = err.meta?.target?.[0] || 'field';
    return res.status(409).json({ error: `${field} sudah digunakan` });
  }

  if (err.code === 'P2025') {
    // Prisma record not found
    return res.status(404).json({ error: 'Data tidak ditemukan' });
  }

  if (err.code === 'P2003') {
    // Prisma foreign key violation: the row it points at is gone
    return res.status(404).json({ error: 'Data tidak ditemukan' });
  }

  if (err.code === 'P2023') {
    // Prisma malformed UUID
    return res.status(400).json({ error: 'ID tidak valid' });
  }

  // The message of an unexpected error can hold SQL; it stays in the log.
  const status = err.status || 500;
  res.status(status).json({
    error: status < 500 ? err.message : 'Terjadi kesalahan pada server',
  });
};

module.exports = errorHandler;
