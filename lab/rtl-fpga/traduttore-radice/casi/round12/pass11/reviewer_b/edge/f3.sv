// top=t clocks=clk=2
module t(input clk, rst_n, input [2:0] sel, input [7:0] d, output logic [7:0] q[4], output logic [3:0] cnt, output logic [7:0] x, y);
 logic [3:0] div; always_ff @(posedge clk or negedge rst_n) if (!rst_n) div<=0; else div<=div+1; assign cnt=div;
 for (genvar i=0;i<4;i++) begin : g always_ff @(posedge div[i] or negedge rst_n) if (!rst_n) q[i]<=0; else q[i]<=q[i]+d+i; end
 typedef struct packed {logic ck; logic rn; logic [1:0] m;} ctl_t; ctl_t c; assign c='{ck:div[1]&sel[0], rn:rst_n&~(x==8'd77), m:sel[2:1]};
 always_ff @(posedge c.ck or negedge c.rn) if (!c.rn) x<=8'd5; else case (c.m) 0: x<=x+d; 1: x<=x^d; 2: x<={x[0],x[7:1]}; 3: x<=77; endcase
 always_ff @(negedge clk) y<=x;
endmodule
