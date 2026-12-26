// a status word: the bits that nobody drives stay 0
module flg(input clk, input [3:0] a, output logic [3:0] f); always_ff @(posedge clk) f <= f ^ a; endmodule
module d14(input clk, input [3:0] a, input rd, output [31:0] rdata); logic [31:0] status = '0; flg f(.clk, .a, .f(status[3:0])); assign rdata = rd ? status : 32'h0; endmodule
