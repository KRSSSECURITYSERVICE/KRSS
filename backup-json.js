// Creates a timestamped local backup of the current JSON data store.
// For cloud/off-site backups, schedule this on persistent storage and encrypt the destination.
const fs=require('fs'),path=require('path');
const root=path.resolve(__dirname,'..');
const source=path.join(root,'private','data.json');
const dir=path.join(root,'backups');
if(!fs.existsSync(source)){console.error('Data file not found:',source);process.exit(1)}
const parsed=JSON.parse(fs.readFileSync(source,'utf8'));
if(!parsed||typeof parsed!=='object'||Array.isArray(parsed)){console.error('Data file validation failed; backup cancelled.');process.exit(1)}
fs.mkdirSync(dir,{recursive:true,mode:0o700});
const stamp=new Date().toISOString().replace(/[:.]/g,'-');
const target=path.join(dir,`krss-backup-${stamp}.json`);
const temp=target+'.tmp';
fs.writeFileSync(temp,JSON.stringify({generatedAt:new Date().toISOString(),data:parsed},null,2),{mode:0o600,flag:'wx'});
fs.renameSync(temp,target);
console.log('Backup created:',target);
