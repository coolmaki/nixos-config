#!/usr/bin/env node
import { readFileSync } from 'node:fs';

const [beforePath, afterPath] = process.argv.slice(2);
if (!beforePath || !afterPath) {
  console.error('Usage: node compare-locks.mjs BEFORE.lock AFTER.lock');
  process.exit(2);
}

const before = JSON.parse(readFileSync(beforePath, 'utf8'));
const after = JSON.parse(readFileSync(afterPath, 'utf8'));

function directInputs(lock) {
  return lock.nodes[lock.root].inputs;
}

function nodeFor(lock, id) {
  return typeof id === 'string' ? lock.nodes[id] : undefined;
}

function revision(node) {
  if (!node) return '—';
  const { locked = {} } = node;
  const source = locked.owner && locked.repo
    ? `${locked.owner}/${locked.repo}`
    : locked.url ?? locked.type ?? 'unknown';
  const version = locked.rev?.slice(0, 12) ?? locked.ref ?? locked.narHash?.slice(0, 18) ?? '?';
  return `${source}@${version}`.replaceAll('|', '\\|');
}

function status(oldNode, newNode, oldId, newId) {
  if (!oldNode) return 'added';
  if (!newNode) return 'removed';
  if (JSON.stringify(oldNode) !== JSON.stringify(newNode)) return 'changed';
  return oldId === newId ? 'unchanged' : 'node ID changed';
}

function printRow(label, oldId, newId) {
  const oldNode = nodeFor(before, oldId);
  const newNode = nodeFor(after, newId);
  const result = status(oldNode, newNode, oldId, newId);
  console.log(`| ${label} | ${revision(oldNode)} → ${revision(newNode)} | ${result} |`);
}

console.log('| Input | Locked before → proposed | Status |');
console.log('| --- | --- | --- |');

const oldDirect = directInputs(before);
const newDirect = directInputs(after);
for (const name of new Set([...Object.keys(oldDirect), ...Object.keys(newDirect)].sort())) {
  printRow(name, oldDirect[name], newDirect[name]);
}

const directIds = new Set([
  before.root,
  after.root,
  ...Object.values(oldDirect).filter((id) => typeof id === 'string'),
  ...Object.values(newDirect).filter((id) => typeof id === 'string'),
]);
for (const id of new Set([...Object.keys(before.nodes), ...Object.keys(after.nodes)].sort())) {
  if (directIds.has(id)) continue;
  const result = status(before.nodes[id], after.nodes[id], id, id);
  if (result !== 'unchanged') printRow(`${id} (transitive)`, id, id);
}
