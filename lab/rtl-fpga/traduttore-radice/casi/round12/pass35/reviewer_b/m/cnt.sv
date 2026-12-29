module cnt(input logic clk, rst, en, output logic [23:0] n); always_ff @(posedge clk) if (rst) n <= 0; else if (en) n <= n + 1; endmodule
module cnt32(input logic clk, rst, output logic [31:0] n); always_ff @(posedge clk) if (rst) n <= 0; else n <= n + 1; endmodule
module down(input logic clk, rst, en, ld, input logic [23:0] v, output logic [23:0] n, output logic z); always_ff @(posedge clk) if (rst) n <= 24'd1000000; else if (ld) n <= v; else if (en && n != 0) n <= n - 1; assign z = n == 0; endmodule
