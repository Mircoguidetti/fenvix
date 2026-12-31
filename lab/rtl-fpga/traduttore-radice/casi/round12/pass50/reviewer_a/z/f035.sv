module t(input clk, input [7:0] a, output logic [7:0] y);
 generate case (3) 1: assign y=a; 3: begin : g wire [7:0] k = ~a; end endcase if (1) assign y = g.k; endgenerate
endmodule
