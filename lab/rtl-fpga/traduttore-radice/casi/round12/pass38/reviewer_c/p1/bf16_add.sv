module bf16_add(input logic clk, rst_n, input logic [15:0] a, b, output logic [15:0] z);
  typedef struct packed { logic s; logic [7:0] e; logic [6:0] m; } bf_t;
  function automatic logic [3:0] lzc(input logic [11:0] x);
    lzc = 4'd12;
    for (int i = 0; i < 12; i++) if (x[i]) lzc = 4'(11 - i);
  endfunction
  bf_t x, y, r_q, r; logic swap; logic [7:0] d; logic [11:0] mx, my, sum; logic sub, st; logic [3:0] n; logic signed [9:0] e;
  assign swap = a[14:0] < b[14:0];
  assign x = swap ? b : a; assign y = swap ? a : b;
  always_comb begin
    d = x.e - y.e; sub = x.s ^ y.s;
    mx = {1'b0, |x.e, x.m, 3'b0};
    my = {1'b0, |y.e, y.m, 3'b0};
    st = 0;
    if (d > 11) begin st = |my; my = '0; end
    else begin for (int i = 0; i < 12; i++) if (i < d) st |= my[i]; my = my >> d; end
    my[0] |= st;
    sum = sub ? mx - my : mx + my;
    n = lzc(sum);
    e = $signed({2'b0,x.e}) + 10'sd1 - $signed({6'b0,n});
    sum = sum << n;
    r.s = x.s; 
    if (sum == 0 || e <= 0) begin r.e = 0; r.m = 0; end
    else if (e >= 255) begin r.e = '1; r.m = 0; end
    else {r.e, r.m} = {e[7:0], sum[10:4]} + 15'(sum[3] & (|sum[2:0] | sum[4]));
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) r_q <= '0; else r_q <= r;
  assign z = r_q;
endmodule
