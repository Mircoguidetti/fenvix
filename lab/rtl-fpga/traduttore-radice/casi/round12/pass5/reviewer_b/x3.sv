//C clk=2
module x3(input clk, input [7:0] a, b, output logic [7:0] m [4]);
 function automatic logic [7:0] inc(input logic [7:0] x); return x + 8'd1; endfunction
 always_ff @(posedge clk) m <= '{inc(a), inc(b), a, b};
endmodule
