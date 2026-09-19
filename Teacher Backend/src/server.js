require('dotenv').config({ path: require('path').resolve(__dirname, '../.env') });

const app = require('./app');
const connectDB = require('./config/db');

const port = process.env.PORT || 8001;

(async () => {
  try {
    await connectDB();
    app.listen(port, '0.0.0.0', () => {
      console.log(`Teacher backend listening on port ${port}`);
    });
  } catch (error) {
    console.error('Teacher backend startup failed:', error.message);
    process.exit(1);
  }
})();