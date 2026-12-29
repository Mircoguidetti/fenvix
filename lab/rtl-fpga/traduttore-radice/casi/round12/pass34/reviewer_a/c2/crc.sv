module t(input clk, rst, en, input [7:0] d, output logic [31:0] crc, output ok);
 function automatic [31:0] nx(input [31:0] c, input [7:0] d); nx = c; for (int i = 0; i < 8; i++) nx = {nx[30:0], 1'b0} ^ ({32{nx[31] ^ d[7-i]}} & 32'h04C11DB7); endfunction
 always_ff @(posedge clk) crc <= rst ? '1 : en ? nx(crc, d) : crc; assign ok = crc == 32'hC704DD7B;
endmodule
