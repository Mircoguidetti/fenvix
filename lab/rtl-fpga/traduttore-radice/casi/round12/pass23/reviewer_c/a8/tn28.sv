
module tn28(input clk, en, input [15:0] a, b, output logic [63:0] y, e); task automatic t(input logic [7:0] q, output logic signed [7:0] r); r=q; endtask always_comb begin logic [31:0] z; t(a,z); y=z; end assign e=32'({{24{a[7]}},a[7:0]}); endmodule 
