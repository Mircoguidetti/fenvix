module k7(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 wire [1:0] cks = {clk2, clk}; for (genvar g = 0; g < 2; g++) begin : h logic [7:0] z; always_ff @(posedge cks[g]) z <= a + g; end assign q = {h[0].z, h[1].z}; assign o = 0;
endmodule
