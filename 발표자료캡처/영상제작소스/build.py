import json, subprocess, re, math, wave, struct, os
import array
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import imageio_ffmpeg
FF=imageio_ffmpeg.get_ffmpeg_exe()
W,H,FPS=1920,1080,20
B=json.load(open("work/bounds.json")); N=len(B)
# 오디오 길이
def dur(i):
    o=subprocess.run([FF,"-i",f"work/a{i+1}.mp3"],capture_output=True,text=True).stderr
    h,m,s=re.search(r"Duration: (\d+):(\d+):([\d.]+)",o).groups(); return int(h)*3600+int(m)*60+float(s)
D=[dur(i) for i in range(N)]
gap=0.7; LEAD=0.3; TOTAL=round(sum(D)+gap*N,2)
starts=[];t=0
for d in D: starts.append(t); t+=d+gap
# 전체 음성 한 줄로 합치기(무음 포함) + 진폭 구하기
filt=";".join(f"[{i}:a]adelay={int((starts[i]+LEAD)*1000)}|{int((starts[i]+LEAD)*1000)}[x{i}]" for i in range(N))
mix="".join(f"[x{i}]" for i in range(N))
cmd=[FF,"-y"]+sum([["-i",f"work/a{i+1}.mp3"] for i in range(N)],[])+["-filter_complex",f"{filt};{mix}amix=inputs={N}:normalize=0,apad=whole_dur={TOTAL}[a]","-map","[a]","-ar","24000","-ac","1","work/voice.wav"]
subprocess.run(cmd,check=True,capture_output=True)
w=wave.open("work/voice.wav");raw=array.array('h');raw.frombytes(w.readframes(w.getnframes()));sr=w.getframerate()
def amp(t):
    a=int(t*sr);seg=raw[a:a+int(sr/FPS)]
    return min(1,(math.sqrt(sum(x*x for x in seg[::4])/max(1,len(seg[::4]))) if len(seg) else 0)/5000)
# 자막 조각(문장 -> 26자 이하 덩어리, 글자 수 비례 시간)
def chunks(s,mx=26):
    # 쉼표 단위로 나누되, 짧은 조각은 앞뒤와 합치고 긴 조각은 띄어쓰기 중간에서 균형 있게 자른다
    parts=[p.strip() for p in re.split(r"(?<=[,!?.])\s*",s) if p.strip()]
    m=[]
    for p in parts:
        if m and (len(m[-1])<8 or len(p)<8) and len(m[-1])+1+len(p)<=mx+6: m[-1]+=" "+p
        else: m.append(p)
    out=[]
    for p in m:
        while len(p)>mx+4:
            mid=len(p)//2; sp=[k for k,c in enumerate(p) if c==" "]
            k=min(sp,key=lambda x:abs(x-mid)) if sp else mid
            out.append(p[:k].strip()); p=p[k:].strip()
        out.append(p)
    return out
subs=[]
for i,bs in enumerate(B):
    for (a,b,txt) in bs:
        cs=chunks(txt); tot=sum(len(c) for c in cs); x=a
        for c in cs:
            l=(b-a)*len(c)/tot; subs.append((starts[i]+LEAD+x-0.0, starts[i]+LEAD+x+l, c)); x+=l
def ts(t): return f"{int(t//3600):02}:{int(t%3600//60):02}:{int(t%60):02},{int(t%1*1000):03}"
open("work/subs.srt","w",encoding="utf-8").write("\n".join(f"{k+1}\n{ts(a)} --> {ts(b)}\n{c}\n" for k,(a,b,c) in enumerate(subs)))
# 그림
SL="slides/슬라이드%d.PNG"
_g=Image.open("gyul.png").convert("RGBA");gy=Image.new("RGBA",(_g.width+90,_g.height),(0,0,0,0));gy.paste(_g,(0,0))  # 오른쪽 여백: 팔을 들어도 안 잘리게
bg_cache={}
# 오른팔만 떼어 어깨 기준으로 흔들기
PIV=(472,300); POLY=[(474,296),(512,296),(512,410),(438,410),(438,372),(452,345),(466,318)]
_m=Image.new("L",gy.size,0);ImageDraw.Draw(_m).polygon(POLY,fill=255);_m=_m.filter(ImageFilter.MaxFilter(9))  # 팔 윗부분 테두리까지 넉넉히 포함
ARM=Image.new("RGBA",gy.size,(0,0,0,0));ARM.paste(gy,(0,0),_m)
_a=gy.split()[3].point(lambda v:v);_a.paste(0,(0,0),_m)
from fix import make_body  # 팔을 떼어 낸 자리를 몸통 색·테두리로 메운 몸통
BODY=Image.new('RGBA',gy.size,(0,0,0,0));BODY.paste(make_body(),(0,0))
_arm_cache={}
def sprite(ang):
    k=round(ang)
    if k not in _arm_cache:
        _arm_cache[k]=Image.alpha_composite(BODY,ARM.rotate(k,center=PIV,resample=Image.BICUBIC))
    return _arm_cache[k]
def bg(i):
    im=Image.new("RGB",(W,H),(255,247,236))
    sl=Image.open(SL%(i+1)).convert("RGB").resize((1600,900),Image.LANCZOS)
    sh=Image.new("RGBA",(W,H),(0,0,0,0));ImageDraw.Draw(sh).rounded_rectangle((34,34,1634,934),24,fill=(80,50,20,70))
    im.paste(Image.alpha_composite(im.convert("RGBA"),sh.filter(ImageFilter.GaussianBlur(14))).convert("RGB"))
    m=Image.new("L",(1600,900),0);ImageDraw.Draw(m).rounded_rectangle((0,0,1599,899),20,fill=255)
    im.paste(sl,(20,20),m)
    d=ImageDraw.Draw(im);ft=ImageFont.truetype("C:/Windows/Fonts/malgunbd.ttf",30)
    d.text((1780,60),"장면 따라 제주",font=ft,fill=(70,90,70),anchor="mm")
    d.text((1780,100),f"{i+1} / {N}",font=ImageFont.truetype("C:/Windows/Fonts/malgun.ttf",26),fill=(150,120,90),anchor="mm")
    return im
FS=ImageFont.truetype("C:/Windows/Fonts/malgunbd.ttf",54)
def frame(t,idx):
    i=min(idx,N-1)
    if i not in bg_cache: bg_cache[i]=bg(i)
    im=bg_cache[i].copy()
    speaking=any(a<=t<=b for (a,b,c) in subs); A=amp(t)
    # 귤복이: 말할 때 통통 + 소리 크기만큼 늘어남
    bob=abs(math.sin(t*4.5))*8*(0.4+A) if speaking else math.sin(t*2)*3
    s=1.0; w0=int(290*s*gy.width/512);h0=int(290*485/512*s)
    ang=(4+20*(0.5+0.5*math.sin(t*3.5))) if speaking else 0
    g=sprite(ang).resize((w0,h0),Image.LANCZOS)
    im.paste(g,(1735-int(290*s)//2,830-h0-int(bob)+20),g)
    # 말풍선 꼬리 없는 자막 막대
    cur=[c for (a,b,c) in subs if a<=t<b]
    if cur:
        txt=cur[0]; bw=int(FS.getlength(txt))+90
        ov=Image.new("RGBA",(W,H),(0,0,0,0));od=ImageDraw.Draw(ov)
        od.rounded_rectangle(((1000-bw//2)-0,962,(1000+bw//2),1050),36,fill=(50,35,20,215))
        im=Image.alpha_composite(im.convert("RGBA"),ov).convert("RGB")
        ImageDraw.Draw(im).text((1000,1006),txt,font=FS,fill=(255,255,255),anchor="mm")
    return im
bounds=starts+[TOTAL]
p=subprocess.Popen([FF,"-y","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-i","work/voice.wav","-c:v","libx264","-pix_fmt","yuv420p","-crf","20","-preset","fast","-c:a","aac","-b:a","160k","-t",str(TOTAL),"-movflags","+faststart","out.mp4"],stdin=subprocess.PIPE,stderr=subprocess.DEVNULL)
idx=0
for f in range(int(TOTAL*FPS)):
    t=f/FPS
    while idx<N-1 and t>=bounds[idx+1]: idx+=1
    p.stdin.write(frame(t,idx).tobytes())
p.stdin.close();p.wait();print("done",D,gap)
