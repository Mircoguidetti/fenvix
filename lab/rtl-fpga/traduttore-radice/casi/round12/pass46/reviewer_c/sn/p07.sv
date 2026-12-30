module p07(input clk, input signed [15:0] x, output logic signed [15:0] y, output logic [15:0] m); // CORDIC, signed shifts in a loop with an array of angles
localparam logic signed [15:0] AT [8] = '{16'sd8192, 16'sd4836, 16'sd2555, 16'sd1297, 16'sd651, 16'sd326, 16'sd163, 16'sd81};
always_ff @(posedge clk) begin automatic logic signed [15:0] a = 16'sd9949, b = '0, z = x, t; for (int i = 0; i < 8; i++) begin t = a; if (z[15]) begin a = a + (b >>> i); b = b - (t >>> i); z = z + AT[i]; end else begin a = a - (b >>> i); b = b + (t >>> i); z = z - AT[i]; end end y <= b; m <= a; end endmodule
