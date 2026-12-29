// exp/softmax LUT with interpolation, const function tables, package params
package lp; typedef logic [15:0] u16; parameter int M=16; typedef u16 tab_t [0:M]; 
 function automatic tab_t mk(); for (int i=0;i<=M;i++) mk[i] = u16'((i*i*37 + 1000*i) >> 2); endfunction
 localparam tab_t T = mk(); endpackage
module b06 import lp::*; (input clk, input vld, input signed [11:0] x, output logic [15:0] y, output logic yv);
 logic [3:0] ix; logic [7:0] fr; logic [15:0] t0,t1; logic [7:0] f1; logic v1; logic signed [16:0] df; 
 wire [11:0] u = x + 12'sh800; assign {ix,fr} = u;
 always_ff @(posedge clk) begin v1<=vld; if (vld) begin t0<=T[ix]; t1<=T[ix+1]; f1<=fr; end yv<=v1; if (v1) y <= 16'(t0 + ((df*$signed({1'b0,f1}) + 25'sd128) >>> 8)); end
 assign df = $signed({1'b0,t1})-$signed({1'b0,t0});
endmodule
