
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 generate if (1) begin : B localparam logic [3:0] S=4'b1x00; if (S==4'b1000) assign g=1; else assign g=0; end if (1) begin : A localparam logic [3:0] S=4'b1000; end endgenerate assign h=0;
endmodule
