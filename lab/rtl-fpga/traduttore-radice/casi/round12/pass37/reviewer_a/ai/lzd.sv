module lzc #(parameter W=8)(input logic [W-1:0] x, output logic [$clog2(W)-1:0] c, output logic z);
 if (W==2) begin assign c=~x[1]; assign z=~|x; end else begin logic [$clog2(W)-2:0] cl,ch; logic zl,zh; lzc #(W/2) h(x[W-1:W/2],ch,zh); lzc #(W/2) l(x[W/2-1:0],cl,zl); assign z=zl&zh; assign c = zh?{1'b1,cl}:{1'b0,ch}; end
endmodule
module lzd(input logic clk, input logic signed [31:0] i, output logic [31:0] f);
 logic [31:0] m,n; logic [4:0] c; logic z; assign m = i<0 ? -i : i; lzc #(32) u(m,c,z); assign n = m<<c; logic [24:0] r; assign r = {1'b0,n[31:8]} + (n[7] & (|n[6:0] | n[8])); 
 always_ff @(posedge clk) f <= z?'0:{i[31], 8'(158-c) + 8'(r[24]), r[24]?r[23:1]:r[22:0]};
endmodule
