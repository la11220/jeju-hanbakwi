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
# 자막: 원본 자막 조각(cues.srt) 그대로, 시간은 음성의 문장 경계 안에서 글자 수에 비례해 배정
from script import SLIDE_CUES
subs=[]
def nsp(s): return len(re.sub(r"\s","",s))
for i,bs in enumerate(B):
    cues=SLIDE_CUES[i]
    # 비공백 글자 위치 -> 시간 (문장별 선형)
    tl=[];c0=0
    for (a,b_,txt) in bs:
        n=nsp(txt);tl.append((c0,c0+n,a,b_));c0+=n
    total=c0;assert total==sum(nsp(c) for c in cues),(i+1,total,sum(nsp(c) for c in cues))
    def at(c):
        for (s0,s1,a,b_) in tl:
            if c<=s1 or (s0,s1,a,b_)==tl[-1]: return a+(b_-a)*(c-s0)/max(1,s1-s0)
    pos=0;ranges=[]
    for c in cues: ranges.append((pos,pos+nsp(c)));pos+=nsp(c)
    for k,c in enumerate(cues):
        a=at(ranges[k][0]); e=at(ranges[k+1][0]) if k+1<len(cues) else at(ranges[k][1])
        subs.append((starts[i]+LEAD+a,starts[i]+LEAD+e,c))
def ts(t): return f"{int(t//3600):02}:{int(t%3600//60):02}:{int(t%60):02},{int(t%1*1000):03}"
open("work/subs.srt","w",encoding="utf-8").write("\n".join(f"{k+1}\n{ts(a)} --> {ts(b)}\n{c}\n" for k,(a,b,c) in enumerate(subs)))
# 그림
SL="s6/슬라이드%d.PNG"
_g=Image.open("gyul.png").convert("RGBA");gy=Image.new("RGBA",(_g.width+90,_g.height),(0,0,0,0));gy.paste(_g,(0,0))  # 오른쪽 여백: 팔을 들어도 안 잘리게
bg_cache={}
# 오른팔만 떼어 어깨 기준으로 흔들기
PIV=(472,300); POLY=[(474,296),(512,296),(512,410),(438,410),(438,372),(452,345),(466,318)]
_m=Image.new("L",gy.size,0);ImageDraw.Draw(_m).polygon(POLY,fill=255);_m=_m.filter(ImageFilter.MaxFilter(9))  # 팔 윗부분 테두리까지 넉넉히 포함
ARM=Image.new("RGBA",gy.size,(0,0,0,0));ARM.paste(gy,(0,0),_m)
_a=gy.split()[3].point(lambda v:v);_a.paste(0,(0,0),_m)
from fix import make_body  # 팔을 떼어 낸 자리를 몸통 색·테두리로 메운 몸통
BODY=Image.new('RGBA',gy.size,(0,0,0,0));BODY.paste(make_body(),(0,0))
from fix import make_ring
_ring=Image.new('RGBA',gy.size,(0,0,0,0));_ring.paste(make_ring(),(0,0))
ARM=Image.alpha_composite(ARM,_ring)  # 팔 안쪽 테두리 추가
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
BOB_AMP=14.0
SPR_W=int(290*gy.width/512);SPR_H=int(290*485/512)
SPR=gy.resize((SPR_W,SPR_H+2),Image.LANCZOS)  # 위아래 1px 여유
def frame(t,idx):
    i=min(idx,N-1)
    if i not in bg_cache: bg_cache[i]=bg(i)
    im=bg_cache[i].copy()
    # 귤복이: 2초 주기로 위로 1초, 아래로 1초(부드러운 코사인 곡선), 소리·말 여부와 상관없이 일정
    bob=BOB_AMP*(0.5-0.5*math.cos(2*math.pi*t/2.0))        # 0 -> 최대 -> 0
    yf=830-SPR_H+20-bob; iy=math.floor(yf); fy=yf-iy         # 소수점 이동은 보간으로 처리해 떨림 방지
    g=SPR.transform(SPR.size,Image.AFFINE,(1,0,0,0,1,-fy),resample=Image.BICUBIC)
    im.paste(g,(1735-290//2,iy),g)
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
