module x9(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
always_ff @(posedge clk) begin q <= a; if (b[0]) q[3:0] <= b[7:4]; if (b[1]) q <= {q[3:0], q[7:4]}; end
always_ff @(posedge clk) {r, s} <= b[2] ? {s, a} : {r, s} + {8'b0, a};
endmodule
