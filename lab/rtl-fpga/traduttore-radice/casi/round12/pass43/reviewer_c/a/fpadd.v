// bfloat16/fp16 adder, two pipe stages, old style verilog
module fp_add (clk, rst_n, en, a, b, sub, y, flags);
parameter EW = 8;
parameter MW = 7;
input clk, rst_n, en, sub;
input [EW+MW:0] a, b;
output [EW+MW:0] y;
output [2:0] flags;
reg [EW+MW:0] y;
reg [2:0] flags;
wire sa = a[EW+MW];
wire sb = b[EW+MW] ^ sub;
wire [EW-1:0] ea = a[MW +: EW], eb = b[MW +: EW];
wire [MW:0] ma = {|ea, a[MW-1:0]};
wire [MW:0] mb = {|eb, b[MW-1:0]};
wire swap = {ea, ma} < {eb, mb};
wire [EW-1:0] el = swap ? eb : ea;
wire [EW-1:0] es = swap ? ea : eb;
wire [MW:0] ml = swap ? mb : ma;
wire [MW:0] ms = swap ? ma : mb;
wire sl = swap ? sb : sa;
wire [EW-1:0] d = el - es;
wire [2*MW+4:0] ext = {ms, {(MW+4){1'b0}}};
wire [2*MW+4:0] shf = (d > MW+4) ? 0 : ext >> d;
wire sticky = (d > MW+4) ? |ms : |shf[MW:0];
wire [MW+3:0] al = {shf[2*MW+4:MW+2], shf[MW+1], sticky};
wire a_nan = (&ea) & (|a[MW-1:0]);
wire b_nan = (&eb) & (|b[MW-1:0]);
wire a_inf = (&ea) & ~(|a[MW-1:0]);
wire b_inf = (&eb) & ~(|b[MW-1:0]);
reg [MW+4:0] sum_r;
reg [EW-1:0] el_r;
reg sl_r, nan_r, inf_r, infs_r;
always @(posedge clk or negedge rst_n)
  if (~rst_n) begin
    sum_r <= 0; el_r <= 0; sl_r <= 0; nan_r <= 0; inf_r <= 0; infs_r <= 0;
  end else if (en) begin
    sum_r <= (sa ^ sb) ? {ml, 3'b0} - al : {ml, 3'b0} + al;
    el_r <= el; sl_r <= sl;
    nan_r <= a_nan | b_nan | (a_inf & b_inf & (sa ^ sb));
    inf_r <= a_inf | b_inf;
    infs_r <= a_inf ? sa : sb;
  end
// normalise
reg [4:0] lz;
integer k;
always @(sum_r) begin : lzc
  lz = MW+5;
  for (k = 0; k < MW+5; k = k + 1)
    if (sum_r[k]) lz = MW+4 - k;
end
reg signed [EW+1:0] e_n;
reg [MW+4:0] m_n;
reg [MW+1:0] m_rnd;
reg ru;
always @* begin
  m_n = sum_r << lz;
  e_n = $signed({2'b0, el_r}) - $signed({1'b0, lz}) + 1;
  ru = m_n[3] & (m_n[4] | (|m_n[2:0]));
  m_rnd = {1'b0, m_n[MW+4:4]} + ru;
  if (m_rnd[MW+1]) begin m_rnd = m_rnd >> 1; e_n = e_n + 1; end
end
always @(posedge clk or negedge rst_n)
  if (~rst_n) begin y <= 0; flags <= 0; end
  else if (en) begin
    flags <= 3'b000;
    if (nan_r) begin y <= {1'b0, {EW{1'b1}}, 1'b1, {(MW-1){1'b0}}}; flags[2] <= 1; end
    else if (inf_r) y <= {infs_r, {EW{1'b1}}, {MW{1'b0}}};
    else if (sum_r == 0 || e_n <= 0) begin y <= {sl_r & (|sum_r), {(EW+MW){1'b0}}}; flags[0] <= |sum_r; end
    else if (e_n >= (1<<EW)-1) begin y <= {sl_r, {EW{1'b1}}, {MW{1'b0}}}; flags[1] <= 1; end
    else y <= {sl_r, e_n[EW-1:0], m_rnd[MW-1:0]};
  end
endmodule
