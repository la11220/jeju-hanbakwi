import asyncio, json, sys, edge_tts
from script import LINES
VOICE="ko-KR-SunHiNeural"; RATE=sys.argv[1] if len(sys.argv)>1 else "+0%"; PITCH="+6Hz"
async def one(i,t):
    c=edge_tts.Communicate(t,VOICE,rate=RATE,pitch=PITCH,boundary="SentenceBoundary")
    b=[];f=open(f"work/a{i+1}.mp3","wb")
    async for m in c.stream():
        if m["type"]=="audio": f.write(m["data"])
        elif m["type"]=="SentenceBoundary": b.append((m["offset"]/1e7,(m["offset"]+m["duration"])/1e7,m["text"]))
    f.close(); return b
async def main():
    r=[await one(i,t) for i,t in enumerate(LINES)]
    json.dump(r,open("work/bounds.json","w"),ensure_ascii=False)
asyncio.run(main())
