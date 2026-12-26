
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=12'(signed'(a)); assign h={{4{a[7]}},a};
endmodule
