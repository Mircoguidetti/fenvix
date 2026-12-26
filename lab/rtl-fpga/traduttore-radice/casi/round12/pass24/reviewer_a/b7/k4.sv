module k4(input clk, input [7:0] d, input [1:0] m, output logic [7:0] q, w, output logic [7:0] z);
logic [7:0] t, u; always_comb begin t = d; case (m) 0: t = d + 1; 1: begin u = d; t = u ^ 8'h55; end 2: t = t << 1; default:; endcase w = t; end
always_ff @(posedge clk) begin u2 = d; u2 = u2 + q; q <= u2; z = u2 - 1; end logic [7:0] u2;
endmodule
