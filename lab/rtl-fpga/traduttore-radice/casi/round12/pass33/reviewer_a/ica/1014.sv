module t(input clk, input signed [2:0] i0, input [12:0] i1, input [31:0] i2, input [12:0] i3, input signed [12:0] i4, output [12:0] o0, output signed [2:0] o1, output [12:0] o2, output signed [12:0] o3, output [0:0] o4, output logic [7:0] c0, output [12:0] qr0, output [0:0] qr1, output [2:0] qr2, output [2:0] qr3);
  logic [12:0] r0;
  logic signed [0:0] r1;
  logic [2:0] r2;
  logic signed [2:0] r3;
  function automatic signed [31:0] f0(input signed [2:0] x, input [7:0] y); f0 = ((x >>> x) % 10); endfunction
  function automatic [0:0] f1(input [0:0] x, input [0:0] y); f1 = x; if ((-x)) f1 = f1 ^ $unsigned(x); for (int k=0;k<3;k++) f1 = {f1, 1'b0} + (32'hffffffff << 33); endfunction
  assign o0 = i4[6];
  wire [31:0] w0 = ((i4[12] >>> i0) >= (r2 == r2[2:0]));
  assign o1 = (r1 << 64);
  wire [12:0] w1 = ({i2, r1, i2} & {32'h1, i1, r0});
  assign o2 = ({4{f0(r3, 3'h4)}} * i1);
  assign o3 = 32'((&(8'h0)));
  wire signed [0:0] w3 = (i1 ^ $unsigned(i4[1:0]));
  assign o4 = 13'(((r2[0:0] - w0) && {i2}));
  always_ff @(posedge clk) begin
    case (r0[3:0]) 0: r0 <= ((w1[8] * i0[0]) * (w0[14] ^ 32'hffffffff)); 1, 2: r0 <= (3'(i3[4:0]) >> i2[4:0]); 3'h1: r0 <= (i1 ~^ 8'shff); default: r0 <= $unsigned(8'sh1); endcase
    r1 <= 13'(({3{i4}} && (i2 & i2[30:23])));
    r2 <= i2;
    case (i2[3:0]) 0: r3 <= signed'(f0(i3, r0)); 1, 2: r3 <= ({2{r0}} | {4{i0}}); 3'sh5: r3 <= (13'h1fff | i4[9]); default: r3 <= (-r2); endcase
  end
  always_comb begin logic [7:0] v; v = ((-i3[4:4]) >> 33); for (int k=0;k<5;k++) if ((w1 * i1[3])) v = v + $signed(r1); else v[2] = (13'h1c79 >> 64); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
