
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic [1:0] IDLE=0,RUN=1; logic [1:0] x; always_ff @(posedge clk) x<=a[1:0]; always_comb begin g=0; unique if (x==IDLE) g=1; else if (x==RUN) g=2; else g=3; end assign h=x==0?1:x==1?2:3;
endmodule
