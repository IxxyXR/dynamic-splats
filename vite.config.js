import {defineConfig} from 'vite';
import path from 'node:path';
export default defineConfig({
 resolve:{dedupe:['fflate'],alias:{playcanvas:path.resolve('../engine/src/index.js')}},
 server:{fs:{allow:[process.cwd(),path.resolve('../engine/src')]}}
});
