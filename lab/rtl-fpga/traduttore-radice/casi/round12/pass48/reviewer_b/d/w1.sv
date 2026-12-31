module t(input logic clk, rst_n, scan_mode, scan_rst_n, input logic [7:0] d, output logic [7:0] q, output logic [7:0] n);
  wire rst_int_n = scan_mode ? scan_rst_n : rst_n; logic [1:0] rs;
  always_ff @(posedge clk or negedge rst_int_n) if (!rst_int_n) rs <= '0; else rs <= {rs[0], 1'b1};
  wire rn = scan_mode ? scan_rst_n : rs[1];
  always_ff @(posedge clk or negedge rn) if (!rn) q <= 8'h11; else q <= d;
  always_ff @(posedge clk or negedge rst_int_n) if (!rst_int_n) n <= 0; else n <= n + 1;
endmodule
