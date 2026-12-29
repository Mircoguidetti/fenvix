// DMA style: nested counters, structs of config, stride multiplication, byte lanes align with shifts by variable; signed address
package dp; typedef struct packed {logic [15:0] base; logic signed [7:0] sx; logic signed [11:0] sy; logic [3:0] nx,ny;} c_t; endpackage
module q8 import dp::*;(input clk,rst,input c_t c,input go,input ack,output logic req,output logic [15:0] ad,output logic last,output logic [3:0] be,input [31:0] di,output logic [31:0] dq);
 c_t q; logic [3:0] x,y; logic signed [19:0] off; logic [1:0] o; assign off=q.sx*$signed({1'b0,x})+q.sy*$signed({1'b0,y}); assign ad=q.base+off[15:0]; assign last=x==q.nx&&y==q.ny; assign o=ad[1:0]; assign be=4'hf<<o; logic [31:0] h;
 always_ff @(posedge clk) if(rst) begin req<=0; x<=0; y<=0; q<='0; h<=0; end else if(!req) begin if(go) begin req<=1; q<=c; x<=0; y<=0; end end else if(ack) begin h<=di; if(last) req<=0; else if(x==q.nx) begin x<=0; y<=y+1; end else x<=x+1; end
 assign dq=32'({di,h}>>(8*o));
endmodule
