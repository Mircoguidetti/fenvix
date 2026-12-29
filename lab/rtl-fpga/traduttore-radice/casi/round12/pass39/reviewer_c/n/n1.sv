// clock mux glitchless + divided clocks + fifo between; ddr output; falling edge capture (source sync)
module n1(input clk, input ckb, input rn, input sel, input [7:0] d, output logic [7:0] q, output ddr, output co, output logic [3:0] cnt);
 logic a1,a2,b1,b2; always_ff @(posedge clk or negedge rn) if (!rn) a1<=0; else a1<=~sel&~b2; always_ff @(negedge clk or negedge rn) if (!rn) a2<=0; else a2<=a1; always_ff @(posedge ckb or negedge rn) if (!rn) b1<=0; else b1<=sel&~a2; always_ff @(negedge ckb or negedge rn) if (!rn) b2<=0; else b2<=b1;
 wire mc=(clk&a2)|(ckb&b2); assign co=mc; always_ff @(posedge mc or negedge rn) if (!rn) cnt<=0; else cnt<=cnt+1; logic [7:0] x; always_ff @(posedge mc) x<=d; always_ff @(negedge clk) q<=x; assign ddr=clk?q[0]:q[1];
endmodule
