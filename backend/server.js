const app = require('./src/app');
const { port } = require('./src/config/database.js'); 

app.listen(port, () => {
    console.log(`Servidor ejecutandose en http://localhost:${port}`);
    console.log(`Base de datos: ${process.env.DB_NAME}`);
});