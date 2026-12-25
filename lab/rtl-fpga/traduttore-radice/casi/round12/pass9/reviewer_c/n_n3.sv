module n3(input clk, rst_n, push, pop, input [31:0] din, output logic [31:0] dout, output full, empty, output logic [4:0] cnt, output logic [4:0] wg, output logic [15:0] crc);
 logic [31:0] mem [16]; logic [4:0] wp, rp; assign full = (wp - rp) == 16; assign empty = wp == rp; assign cnt = wp - rp; assign wg = wp ^ (wp >> 1);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin if (push & ~full) wp <= wp + 1; if (pop & ~empty) rp <= rp + 1; end
 always_ff @(posedge clk) if (push & ~full) mem[wp[3:0]] <= din;
 always_ff @(posedge clk) dout <= mem[rp[3:0]];
 function automatic [15:0] f(input [15:0] c, input [31:0] d); f = c; for (int i=31;i>=0;i--) f = {f[14:0],1'b0} ^ ((f[15]^d[i]) ? 16'h1021 : 16'h0); endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) crc <= '1; else if (push) crc <= f(crc, din);
endmodule
