module k20(input clk, input [7:0] d, output logic [7:0] q); // time stamps and display under translate
always_ff @(posedge clk) begin q <= d; if (d == 8'hff) $display("x %0d", d); assert (d != 8'hfe) else $error("bad"); end cover property (@(posedge clk) d == 3); endmodule
