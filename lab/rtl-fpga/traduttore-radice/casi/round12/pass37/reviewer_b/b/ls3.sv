// requantize: multiply, rounding shift, zero point, clamp
module ls3(input clk,input v,input signed [31:0] acc,input [15:0] mul,input [4:0] sh,input signed [8:0] zp,input [7:0] lo,hi,output logic [7:0] q,output logic qv,output logic signed [31:0] r2);
  logic signed [48:0] p; logic signed [48:0] r; logic [4:0] s1; logic v1; logic signed [48:0] z;
  always_ff @(posedge clk) begin p<=acc*$signed({1'b0,mul}); s1<=sh; v1<=v; end
  assign r = (p + (s1==0?49'sd0:(49'sd1<<<(s1-1))))>>>s1; assign z = r+zp;
  always_ff @(posedge clk) begin qv<=v1; if(v1) q <= z<$signed({1'b0,lo}) ? lo : z>$signed({1'b0,hi}) ? hi : z[7:0]; r2 <= r[48:31]=={18{r[31]}} ? r[31:0] : {r[48],{31{~r[48]}}}; end
endmodule
