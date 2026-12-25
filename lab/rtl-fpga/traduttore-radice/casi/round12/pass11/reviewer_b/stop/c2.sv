// top=t
module t(input clk, rst_n, input [2:0] sel, input [7:0] d, output logic [7:0] x); logic [3:0] div; always_ff @(posedge clk or negedge rst_n) if (!rst_n) div<=0; else div<=div+1;
 typedef struct packed {logic ck; logic rn; logic [1:0] m;} ctl_t; ctl_t c; assign c='{ck:div[1]&sel[0], rn:rst_n, m:sel[2:1]};
 always_ff @(posedge c.ck or negedge c.rn) if (!c.rn) x<=8'd5; else case (c.m) 0: x<=x+d; 1: x<=x^d; 2: x<={x[0],x[7:1]}; 3: x<=77; endcase endmodule
