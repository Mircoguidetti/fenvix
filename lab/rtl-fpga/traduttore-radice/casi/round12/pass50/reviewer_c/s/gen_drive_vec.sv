
module gen_drive_vec (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] q; for (genvar i = 0; i < 16; i++) if (i % 2) assign q[i] = d[i]; else always_ff @(posedge clk) q[i] <= d[i]; assign y = q;
endmodule
