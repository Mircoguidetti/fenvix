module fp(input clk, input [15:0] x, y, output reg [15:0] z, output reg inexact);
  // bfloat16 add
  function automatic [3:0] lz(input [11:0] v); lz=12; for(int i=0;i<12;i++) if(v[i]) lz=4'(11-i); endfunction
  logic sx, sy; logic [7:0] ex, ey, d; logic [10:0] mx, my, ms; logic [11:0] sum; logic [11:0] nrm; logic [3:0] n; logic signed [9:0] e; logic st;
  always_comb begin
    if (x[14:0] >= y[14:0]) begin {sx,ex}=x[15:7]; {sy,ey}=y[15:7]; mx={ex!=0,x[6:0],3'b0}; my={ey!=0,y[6:0],3'b0}; end
    else begin {sx,ex}=y[15:7]; {sy,ey}=x[15:7]; mx={ex!=0,y[6:0],3'b0}; my={ey!=0,x[6:0],3'b0}; end
    d = ex-ey; ms = d>10 ? 0 : my>>d; st = d>10 ? |my : |(my & ((11'd1<<d)-11'd1)); ms[0] |= st;
    sum = sx==sy ? mx+ms : mx-ms; n=lz(sum); nrm = sum<<n; e = $signed({2'b0,ex})+1-$signed({6'b0,n});
  end
  always_ff @(posedge clk) begin
    inexact <= |nrm[3:0];
    if (sum==0) z<=0; else if (e<=0) z<={sx,15'b0}; else if (e>=255) z<={sx,8'hff,7'b0};
    else z <= {sx,e[7:0],nrm[10:4]} + 16'(nrm[3] & (nrm[4] | |nrm[2:0]));
  end
endmodule
