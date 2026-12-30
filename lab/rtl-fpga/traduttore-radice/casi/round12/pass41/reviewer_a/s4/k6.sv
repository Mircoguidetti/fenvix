module subicg(input logic ck, e, te, output logic g); logic l; always_latch if (!ck) l = e | te; assign g = ck & l; endmodule
module k6(input logic clk, rst, input logic [7:0] d, output logic [7:0] p, n, output logic [15:0] ddr); always_ff @(posedge clk) if (rst) p <= 0; else p <= d; always_ff @(negedge clk) if (rst) n <= 0; else n <= d ^ p; assign ddr = clk ? {p, n} : {n, p}; endmodule
