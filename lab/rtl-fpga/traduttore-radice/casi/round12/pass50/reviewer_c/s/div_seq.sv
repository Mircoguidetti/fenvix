
module div_seq (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [31:0] r; logic [4:0] n; logic bz; wire [16:0] t = {r[31:15]} - {1'b0, e}; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {bz, n, r} <= '0; else if (!bz) begin if (v) begin bz <= 1; n <= 16; r <= {16'b0, d}; end end else begin r <= t[16] ? {r[30:0], 1'b0} : {t[15:0], r[14:0], 1'b1}; n <= n - 1; if (n == 1) bz <= 0; end assign y = r[15:0];
endmodule
