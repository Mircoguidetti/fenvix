//T d_nest
module d_nest(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
for (genvar g=0;g<4;g++) begin:G if (g%2) begin:O logic [3:0] r; always_ff @(posedge clk) r<=a[g*2-:4]; end else begin:E logic [3:0] r; always_ff @(posedge clk) r<=G[g+1].O.r; end end assign z={G[0].E.r,G[1].O.r,G[2].E.r,G[3].O.r}; assign y=0;
endmodule
