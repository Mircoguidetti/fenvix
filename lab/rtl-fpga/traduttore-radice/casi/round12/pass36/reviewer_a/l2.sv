package cfgp; typedef struct packed {int unsigned n; bit [7:0] w; bit en;} c_t; localparam c_t C [3] = '{'{n:2,w:8,en:1},'{n:3,w:5,en:0},'{n:1,w:13,en:1}}; function automatic int unsigned tot(input c_t c[3]); int unsigned t=0; foreach (c[i]) t += c[i].en ? c[i].n*c[i].w : 1; return t; endfunction endpackage
module l2 import cfgp::*; #(localparam int T=tot(C))(input logic clk, input logic [T-1:0] d, output logic [T-1:0] q, output logic [7:0] z);
 function automatic int off(int k); off=0; for (int i=0;i<k;i++) off += C[i].en ? C[i].n*C[i].w : 1; endfunction
 for (genvar i=0;i<3;i++) begin:g localparam int O=off(i); if (C[i].en) begin:e for (genvar j=0;j<C[i].n;j++) begin:l logic [C[i].w-1:0] r; always_ff @(posedge clk) r <= d[O+j*C[i].w +: C[i].w] + r; assign q[O+j*C[i].w +: C[i].w]=r; end end else begin:n assign q[O]=^d; end end
 let mx(a,b) = a>b?a:b; always_ff @(posedge clk) z <= mx(d[7:0],d[15:8]) ^ 8'($bits(d)); endmodule
