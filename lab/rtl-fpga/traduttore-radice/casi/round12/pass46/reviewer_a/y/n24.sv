module n24(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 typedef logic signed [7:0] sb; sb v [4]; sb mx; always_comb begin mx = -128; foreach (v[k]) if (v[k] > mx) mx = v[k]; end always_ff @(posedge clk) if (en) v <= '{s, v[0], v[1], v[2]}; else v[1:2] <= v[2:3]; assign q = mx; assign o = v[3] >>> 1;
endmodule
