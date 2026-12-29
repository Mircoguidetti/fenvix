module t(input logic clk, rst_n, sop, vld, input logic [31:0] d, input logic [3:0] be, output logic [31:0] crc, output logic ok);
 function automatic logic [31:0] nx(logic [31:0] c, logic [7:0] b); c ^= {24'b0,b}; repeat (8) c = c[0] ? (c>>1) ^ 32'hEDB88320 : c>>1; return c; endfunction
 logic [31:0] c, n; always_comb begin n = sop ? '1 : c; for (int i=0;i<4;i++) if (be[i]) n = nx(n, d[8*i +: 8]); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '1; else if (vld) c <= n; assign crc = ~c, ok = c == 32'hDEBB20E3;
endmodule
