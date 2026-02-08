function getBearerToken(headers) {
  const header = headers.authorization || "";
  return header.startsWith("Bearer ") ? header.slice(7) : null;
}

module.exports = { getBearerToken };
