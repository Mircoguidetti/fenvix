module ci #(parameter int M = 0) (input logic [15:0] x, output logic [15:0] z); case (M) 0: assign z = x; 1: begin : n assign z = ~x; end default: $error("bad"); endcase endmodule
module cond_inst (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
ci #(1) u (d, y);
endmodule
