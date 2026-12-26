module x4 #(parameter string MODE = "FAST", parameter N = 4)(input clk, input [7:0] d, output logic [7:0] o, output e1);
function automatic int lat(input string m); if (m == "FAST") return 1; else if (m == "SLOW") return 3; return 2; endfunction
localparam int L = lat(MODE); if (MODE == "FAST") begin : g assign e1 = L != 1; end else assign e1 = 1; always_ff @(posedge clk) o <= d + L; endmodule
