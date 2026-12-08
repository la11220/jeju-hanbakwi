from PIL import Image,ImageDraw
import math
g=Image.open("gyul.png").convert("RGBA");W,H=g.size;px=g.load()
POLY=[(474,296),(512,296),(512,410),(438,410),(438,372),(452,345),(466,318)]
m=Image.new("L",g.size,0);ImageDraw.Draw(m).polygon(POLY,fill=255)
# 몸통 오른쪽 바깥 가장자리 점들로 원 맞추기
pts=[]
for y in range(130,292,4):
    for x in range(W-1,200,-1):
        if px[x,y][3]>200: pts.append((x+0.5,y)); break
# 최소제곱 원 (x²+y²+Dx+Ey+F=0)
import itertools
A=[[0]*3 for _ in range(3)];B=[0]*3
for x,y in pts:
    r=[x,y,1];t=-(x*x+y*y)
    for i in range(3):
        B[i]+=r[i]*t
        for j in range(3): A[i][j]+=r[i]*r[j]
def solve(A,B):
    n=3;M=[A[i][:]+[B[i]] for i in range(n)]
    for i in range(n):
        p=max(range(i,n),key=lambda r:abs(M[r][i]));M[i],M[p]=M[p],M[i]
        for r in range(n):
            if r!=i:
                f=M[r][i]/M[i][i];M[r]=[a-f*b for a,b in zip(M[r],M[i])]
    return [M[i][n]/M[i][i] for i in range(n)]
D,E,F=solve(A,B);cx,cy=-D/2,-E/2;R=math.sqrt(cx*cx+cy*cy-F)
print("circle",cx,cy,R,len(pts))
# 외곽선 두께 측정
y=250;xs=[x for x in range(W-1,200,-1) if px[x,y][3]>200][0]
T=0
for x in range(xs,xs-20,-1):
    r,gg,b,a=px[x,y]
    if r+gg+b<330: T+=1
    else: break
print("outline T",T,px[xs-1,y],px[xs-T-5,y])

from PIL import ImageFilter
def make_body():
    zone=m.filter(ImageFilter.MaxFilter(7))   # 오려 낸 자리 + 가장자리 3px
    body=g.copy();bp=body.load();zp=zone.load()
    OL=(63,36,36)
    for y in range(280,420):
        for x in range(425,W):
            if not zp[x,y]: continue
            # 4x4 하위 표본으로 원 안쪽 비율(=투명도)
            c=0
            for sy in range(4):
                for sx in range(4):
                    dx=x+(sx+.5)/4-cx;dy=y+(sy+.5)/4-cy
                    if dx*dx+dy*dy<=R*R: c+=1
            c/=16
            if c==0: bp[x,y]=(0,0,0,0);continue
            d=math.hypot(x+.5-cx,y+.5-cy)
            if d>R-T: col=OL
            else:
                k=(R-T-5)/d;sx_=int(cx+(x+.5-cx)*k);sy_=int(cy+(y+.5-cy)*k)
                col=px[sx_,sy_][:3]
            # 오려 낸 곳이거나 가장자리 띠이므로 새 색으로 덮되, 안쪽 몸통(원본 불투명)은 그대로
            bp[x,y]=col+(int(255*c),)
    return body
if __name__=="__main__":
    b=make_body();b.save("body_fixed.png")
    box=(420,260,512,420)
    w=Image.new("RGBA",b.size,(255,255,255,255));w.alpha_composite(b)
    w.crop(box).resize((368,640),Image.LANCZOS).save("hole2.png")
