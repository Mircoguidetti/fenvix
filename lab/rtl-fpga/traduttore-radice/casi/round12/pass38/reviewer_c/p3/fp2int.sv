module fp2int(input logic clk, input logic [31:0] f, output logic signed [15:0] i, output logic nv, output logic [31:0] g, input logic signed [31:0] n);
  logic [7:0] e; logic [23:0] m; logic [39:0] s; logic [16:0] r; logic [15:0] x; assign {e} = f[30:23]; assign m = {|e, f[22:0]};
  always_comb begin s = {m, 16'h0} >> (8'd142 - e); r = '0; nv = 0; x = 0;
    if (e >= 8'd143) begin nv = 1; x = f[31] ? 16'h8000 : 16'h7fff; end else if (e < 8'd126) x = 0;
    else begin r = {1'b0, s[39:24]} + 17'(s[23] && (|s[22:0] || s[24])); if (!f[31] && r > 17'h7fff) begin nv = 1; x = 16'h7fff; end else if (f[31] && r > 17'h8000) begin nv = 1; x = 16'h8000; end else x = f[31] ? 16'(-r) : r[15:0]; end end
  always_ff @(posedge clk) i <= x;
  logic [31:0] a; logic [4:0] z; logic [31:0] y; logic [24:0] q;
  always_comb begin a = n[31] ? -n : n; z = 0; for (int k=0;k<32;k++) if (a[k]) z = 5'(31-k); y = a << z; q = {1'b0,y[31:8]} + 25'(y[7] & (|y[6:0] | y[8])); g = n == 0 ? '0 : {n[31], 8'(8'd158 - z + q[24]), q[24] ? q[23:1] : q[22:0]}; end
endmodule
