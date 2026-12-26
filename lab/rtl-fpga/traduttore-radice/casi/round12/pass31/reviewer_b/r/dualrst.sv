module sync(input clk, input arst_n, output logic o); logic x; always_ff @(posedge clk or negedge arst_n) if(!arst_n) {o,x}<=2'b0; else {o,x}<={x,1'b1}; endmodule
module dualrst(input clk, input por_n, input sw, input [7:0] d, output logic [7:0] q, output logic [7:0] dq, output logic dclk); logic r, half; logic [1:0] c; wire rn=por_n & ~sw; sync s(clk,rn,r);
 always_ff @(posedge clk or negedge r) if(!r) c<=0; else c<=c+1; assign dclk=c[1]; always_ff @(posedge clk or negedge r) if(!r) q<=8'ha5; else q<=q+d;
 always_ff @(posedge dclk or negedge r) if(!r) dq<=0; else dq<=q; endmodule
