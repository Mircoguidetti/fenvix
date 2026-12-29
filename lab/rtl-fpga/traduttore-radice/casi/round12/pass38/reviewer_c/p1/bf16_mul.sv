module bf16_mul(input logic clk, rst_n, input logic vld_i, input logic [15:0] a, b, output logic vld_o, output logic [15:0] z);
  logic s; logic [9:0] e; logic [15:0] m; logic a_nan,b_nan,a_inf,b_inf,a_z,b_z;
  logic [15:0] r; logic [7:0] mr; logic g, st, up; logic [9:0] e2;
  always_comb begin
    a_nan = &a[14:7] && |a[6:0]; b_nan = &b[14:7] && |b[6:0];
    a_inf = &a[14:7] && ~|a[6:0]; b_inf = &b[14:7] && ~|b[6:0];
    a_z = ~|a[14:7]; b_z = ~|b[14:7];
    s = a[15]^b[15];
    e = {2'b0,a[14:7]} + {2'b0,b[14:7]} - 10'd127;
    m = {1'b1,a[6:0]} * {1'b1,b[6:0]};
    if (m[15]) begin mr = {1'b0,m[14:8]}; g = m[7]; st = |m[6:0]; e2 = e + 1; end
    else begin mr = {1'b0,m[13:7]}; g = m[6]; st = |m[5:0]; e2 = e; end
    up = g & (st | mr[0]);
    mr = mr + 8'(up);
    if (mr[7]) e2 = e2 + 1'b1;
    if (a_nan | b_nan | (a_inf & b_z) | (b_inf & a_z)) r = 16'h7fc0;
    else if (a_inf | b_inf) r = {s, 8'hff, 7'h0};
    else if (a_z | b_z | $signed(e2) <= 0) r = {s, 15'h0};
    else if ($signed(e2) >= 255) r = {s, 8'hff, 7'h0};
    else r = {s, e2[7:0], mr[6:0]};
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin vld_o <= 0; z <= '0; end else begin vld_o <= vld_i; if (vld_i) z <= r; end
endmodule
