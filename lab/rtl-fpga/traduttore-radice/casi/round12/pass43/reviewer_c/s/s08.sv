module s08(input clk, input [1:0] m, input [15:0] a, b, output logic [15:0] y); // let/param functions with string param
 parameter string MODE = "ADD"; parameter real FRAC = 1.5; localparam int K = int'(FRAC * 256.0);
 generate if (MODE == "ADD") begin assign y = a + b * K; end else begin assign y = a - b; end endgenerate endmodule
