"""largest memory that one `initial` loop may clear: steps of the runner, without the bench"""
import sys,os,tempfile,shutil; sys.path.insert(0,sys.argv[1]); sys.setrecursionlimit(20000); import tree,netlist
def ok(n):
    d=tempfile.mkdtemp(); f=d+"/m.sv"; open(f,"w").write(f"module m(input clk, input we, input [16:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [{n}]; initial for (int i = 0; i < {n}; i++) m[i] = 0; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule")
    try: tree.verilator([f],"m",d+"/v"); netlist.translate(tree.load(d+"/v",([f],"m",())),{"clk":(2,0)}); return True
    except tree.Stop as e: return "too many" not in str(e)
    finally: shutil.rmtree(d)
lo,hi=60000,140000
while hi-lo>200:
    m=(lo+hi)//2
    if ok(m): lo=m
    else: hi=m
print(sys.argv[1][:40],"passes",lo,"stops",hi)
