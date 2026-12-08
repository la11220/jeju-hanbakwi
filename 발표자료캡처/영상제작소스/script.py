# 슬라이드별 귤복이 대사. 자막 원본(cues.srt)의 글을 슬라이드별로 묶어서 그대로 읽는다.
import re
GROUPS=[3,3,4,2,3,1,3,5,4,6,4]   # 슬라이드 1~11에 들어가는 자막 조각 개수(5쪽: 풍경 3줄, 6쪽: 1줄)
def read_cues(path="cues.srt"):
    txt=open(path,encoding="utf-8-sig").read().replace("\r","")
    out=[]
    for blk in re.split(r"\n\s*\n",txt.strip()):
        ls=blk.split("\n")
        out.append(" ".join(ls[2:]).strip())
    return out
CUES=read_cues()
assert sum(GROUPS)==len(CUES),(sum(GROUPS),len(CUES))
SLIDE_CUES=[];i=0
for g in GROUPS: SLIDE_CUES.append(CUES[i:i+g]); i+=g
LINES=[" ".join(c) for c in SLIDE_CUES]
