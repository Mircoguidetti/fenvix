
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 typedef enum logic [1:0] {IDLE,RUN,DONE} S; S x; always_ff @(posedge clk) x<=S'(a[1:0]); always_comb begin g=0; unique if (x==IDLE) g=1; else if (x==RUN) g=2; else g=3; end assign h=x==0?1:x==1?2:3;
endmodule
