require('dotenv').config();

const app = require('./src/app');
const connectDB = require('./src/config/db');

const port = process.env.PORT || 8001;

(async () => {
  try {
    await connectDB();
    app.listen(port, '0.0.0.0', () => console.log(`Teacher backend listening on port ${port}`));
  } catch (error) {
    console.error('Teacher backend startup failed:', error.message);
    process.exit(1);
  }
})();
