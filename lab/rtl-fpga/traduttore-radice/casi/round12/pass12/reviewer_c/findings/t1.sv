// registers on both sides of an instance with the same names, a loop written with <= in a function call, struct memory, enable latch
module t1_f #(parameter D = 4, W = 40)(input clk, rst, input push, pop, input [W-1:0] d, output logic [W-1:0] q, output full, empty);
  typedef struct packed {logic par; logic [W-1:0] d;} e_t; e_t m [D]; logic [$clog2(D):0] wp, rp;
  assign full = wp - rp == D, empty = wp == rp; wire e_t head = m[rp[$clog2(D)-1:0]]; assign q = head.d ^ {W{^head != 0}};
  always_ff @(posedge clk or posedge rst) if (rst) begin wp <= 0; rp <= 0; end else begin
    if (push && !full) begin m[wp[$clog2(D)-1:0]] <= '{par: ^d, d: d}; wp <= wp + 1; end
    if (pop && !empty) rp <= rp + 1; end
endmodule
module t1(input clk, rst, input [3:0] c, input [69:0] d, output logic [69:0] q, output logic [39:0] z, output f, e, output logic [5:0] n);
  wire f2, e2; logic [69:0] m; wire [69:0] h;
  t1_f #(.D(4), .W(70)) a(.clk, .rst, .push(c[0]), .pop(c[1]), .d, .q(h), .full(f), .empty(e));
  t1_f b(.clk, .rst, .push(~e), .pop(c[2]), .d(40'(h >> c)), .q(z), .full(f2), .empty(e2));
  always_ff @(posedge clk) begin m <= (h + d) >> {f2, c}; q <= $signed(h) < $signed(m) ? h - m : {<<8{m}}; n <= $countones(h[69:33]) + 6'(e2); end
endmodule
