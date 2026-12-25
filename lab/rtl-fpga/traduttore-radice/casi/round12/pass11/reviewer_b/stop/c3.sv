// top=t
module rsync(input clk, arst_n, output rst_n); logic [2:0] s; always_ff @(posedge clk or negedge arst_n) if (!arst_n) s<='0; else s<={s[1:0],1'b1}; assign rst_n=s[2]; endmodule
module t(input clk, arst_n, sw, input [7:0] d, output logic [7:0] a, b, output logic [3:0] w); logic r0, r1; rsync u(clk,arst_n,r0); rsync v(clk,r0&~sw,r1);
 always_ff @(posedge clk or negedge r0) if (!r0) a<='1; else a<=a+d; always_ff @(posedge clk or negedge r1) if (!r1) b<=a; else b<=b^d; always_ff @(posedge clk or negedge r1) if (!r1) w<='0; else if (w!=9) w<=w+1; endmodule
