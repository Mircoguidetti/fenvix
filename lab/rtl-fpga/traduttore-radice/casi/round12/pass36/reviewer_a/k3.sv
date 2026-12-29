// multi-lane fp8 dot, function returning struct, casez one hot, localparam arrays, for with step
package k3p; typedef struct packed {logic s; logic [4:0] e; logic [3:0] m;} dec_t; localparam int unsigned LAT [4] = '{1,2,4,8}; localparam logic [15:0][7:0] TB = '{0:8'h10,1:8'h21,2:8'h33,default:8'h5a};
 function automatic dec_t dec(input logic [7:0] x); dec_t r; r.s=x[7]; r.e=x[6:2]; r.m={1'b0,|x[6:2],x[1:0]}; casez (x[6:0]) 7'b11111??: r = '{s:x[7], e:5'd31, default:'0}; 7'b00000??: r.e=1; default:; endcase return r; endfunction endpackage
module k3 import k3p::*; (input logic clk, input logic [7:0][7:0] a, b, output logic signed [47:0] sum, output logic [7:0] t, output logic [31:0] lt);
 logic signed [47:0] s; always_comb begin s='0; for (int i=0;i<8;i+=2) begin dec_t x, y; logic [7:0] p; logic [5:0] e; x=dec(a[i]); y=dec(b[i+1]); p=x.m*y.m; e=6'(x.e)+y.e; if (x.s^y.s) s-=48'(p)<<(e>40?40:e); else s+=48'(p)<<(e>40?40:e); end end
 always_ff @(posedge clk) begin sum<=s; t<=TB[a[0][3:0]]+TB[b[0][7:4]]; lt<=LAT[a[1][1:0]]*LAT[b[1][1:0]]; end endmodule
