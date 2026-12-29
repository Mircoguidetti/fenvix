module t(input clk, input signed [129:0] i0, input [0:0] i1, input signed [30:0] i2, input signed [0:0] i3, input signed [94:0] i4, output [129:0] o0, output signed [63:0] o1, output [30:0] o2, output [94:0] o3, output [94:0] o4, output logic [129:0] c0, output [94:0] qr0, output [0:0] qr1, output [127:0] qr2, output [129:0] qr3);
  logic signed [94:0] r0;
  logic [0:0] r1;
  logic [127:0] r2;
  logic [129:0] r3;
  function automatic [129:0] f0(input [0:0] x, input signed [127:0] y); f0 = (x ~^ x); if ({y[26], y}) f0 = f0 ^ (-x); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + $unsigned(64'sh8000000000000000); endfunction
  function automatic [0:0] f1(input signed [127:0] x, input signed [94:0] y); f1 = {(y ~^ x[82:0]), (y % 5)}; endfunction
  assign o0 = $countones(f0((~64'h48d5ceb6cfb65604), (r0 * r2)));
  assign o1 = (31'((~31'h122cea4)) || ((r2[72] ? i3 : i4) && {4{64'sh8000000000000000}}));
  assign o2 = (i1 << 31);
  assign o3 = ((&((i2 >= r3))) << i1);
  wire [0:0] w3 = i4;
  assign o4 = (~|(((i0[91] << 31) >= i2)));
  always_ff @(posedge clk) begin
    case (i2[3:0]) 0: r0 <= ({i1, i3, 64'shffffffffffffffff} && {i2, 64'sh1, r3}); 1, 2: r0 <= ({r0, 1'h1} / 5); 3'sh4: r0 <= $unsigned(64'h1); default: r0 <= (i2 ~^ i2); endcase
    case (i2[6:0]) 0: r1 <= ((i2 << 32) >>> 31); 1, 2: r1 <= ({w3, i1, r0} ^ {64'h689db4522ab41f28, i4}); 3'sh4: r1 <= (i4[i4[4:0] +: 36] >> r3[4:0]); default: r1 <= (~&(i3)); endcase
    r2 <= i4; r2[i0[4:0] +: 78] <= $unsigned({i4, 64'ha5a6a8bd153be480, i2});
    if (i1) r3 <= ((31'h40000000 ~^ r0[22]) ? (r2 ^ i4) : {i4[91]}); else r3 <= $countones(r2[70:38]);
  end
  always_comb begin logic [129:0] v; v = ((i1 % 5) && (64'h1 || r1)); for (int k=0;k<5;k++) if ({64'hffffffffffffffff, r1}) v = v + (i4[i1 +: 30] == r3); else v[45] = (r0 - i2); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
