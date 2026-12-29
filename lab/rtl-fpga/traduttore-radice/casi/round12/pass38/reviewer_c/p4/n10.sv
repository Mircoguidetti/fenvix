module n10(input logic clk, rst_n, en, input logic [7:0] d, output logic [7:0] cnt, output logic [15:0] acc, output logic ov);
  logic [16:0] s; assign s = acc + d; always_ff @(posedge clk, negedge rst_n) if (!rst_n) {cnt, acc} <= '0; else if (en) begin cnt <= cnt + 1'b1; acc <= s[16] ? 16'hffff : s[15:0]; end assign ov = s[16];
  assert property (@(posedge clk) disable iff (!rst_n) en |-> !$isunknown(d)); always @(posedge clk) if (rst_n) assert (cnt <= 255) else $error("x");
endmodule
