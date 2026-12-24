module p04_pk2d_en(input clk, input e, input [7:0] a, output logic [7:0] q); logic [1:0][7:0] r; always_ff @(posedge clk) if (e) begin r[0] <= a; r[1] <= r[0]; end assign q = r[1]; endmodule
