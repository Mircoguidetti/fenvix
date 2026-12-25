module g7(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] x; task t; o = x; endtask always_comb begin t(); x = d; end
endmodule
