module t(input clk, rst, en, sof, input [7:0] d, output logic [31:0] crc, output logic ok, output logic [15:0] c16);
  function automatic [31:0] nx(input [31:0] c, input [7:0] b); reg fb; begin nx = c; for (int i = 0; i < 8; i++) begin fb = nx[0] ^ b[i]; nx = nx >> 1; if (fb) nx ^= 32'hEDB88320; end end endfunction
  function [15:0] n16(input [15:0] c, input [7:0] b); integer i; begin n16 = c; for (i = 7; i >= 0; i = i - 1) n16 = {n16[14:0], 1'b0} ^ ({16{n16[15] ^ b[i]}} & 16'h1021); end endfunction
  reg [31:0] c;
  always @(posedge clk) if (rst) begin c <= '1; c16 <= 16'hffff; end else if (en) begin c <= nx(sof ? 32'hffffffff : c, d); c16 <= n16(c16, d); end
  assign crc = ~c; assign ok = c == 32'hDEBB20E3;
endmodule
