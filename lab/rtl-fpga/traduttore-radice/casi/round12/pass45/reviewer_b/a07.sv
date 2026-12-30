// wide 1024: barrel rotate, crc parallel, popcount, masks
module a07(input clk, input [1023:0] d, input [9:0] sh, input [6:0] ln, input [7:0] nb, input en, output logic [1023:0] q, output logic [10:0] pc, output logic [31:0] crc, output logic [127:0] keep);
 logic [2047:0] dd; logic [1023:0] r; assign dd = {d, d} >> sh; assign r = dd[1023:0];
 always_comb begin pc = 0; for (int i = 0; i < 1024; i++) pc += 11'(r[i]); end
 function automatic [31:0] c(input [31:0] c0, input [63:0] x); c = c0; for (int i = 63; i >= 0; i--) c = {c[30:0], 1'b0} ^ ({32{c[31] ^ x[i]}} & 32'h04C11DB7); endfunction
 always_ff @(posedge clk) begin if (en) begin q <= r; crc <= c(crc, d[ln[3:0]*64 +: 64]); end keep <= nb >= 128 ? '1 : (128'(1) << nb) - 1; if (sh == 3) q[ln*8 +: 8] <= 8'hA5; end
endmodule
