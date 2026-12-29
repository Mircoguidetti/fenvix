module t(input clk, input [12:0] i0, input [0:0] i1, input [7:0] i2, input [12:0] i3, input [2:0] i4, output [2:0] o0, output signed [2:0] o1, output [0:0] o2, output [0:0] o3, output [0:0] o4, output logic [0:0] c0, output [31:0] qr0, output [0:0] qr1, output [31:0] qr2, output [31:0] qr3);
  logic signed [31:0] r0;
  logic signed [0:0] r1;
  logic [31:0] r2;
  logic signed [31:0] r3;
  function automatic [12:0] f0(input [2:0] x, input [2:0] y); f0 = (y - x[1]); if ((y[0:0] & y[2])) f0 = f0 ^ {y, y}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (1'h1 % 4); endfunction
  function automatic signed [7:0] f1(input signed [12:0] x, input [2:0] y); f1 = ((8'shff ? x : y) < (-13'shf88)); endfunction
  assign o0 = $countones(i0[i2[1:0] +: 10]);
  wire signed [12:0] w0 = ((1'sh1 ? 13'h0 : 13'h1fff) < (i3 & i2[2:0]));
  assign o1 = r0;
  assign o2 = (|($signed((8'shff ^ i3[11:0]))));
  assign o3 = (((1'h1 ^ i0[0:0]) != (r1 < 13'sh0)) >>> r3[4:0]);
  assign o4 = ((~{r3, r0, 32'h0}) & ({4{13'h149f}} - i2[4:1]));
  wire [7:0] w4 = ((r0[i3[3:0] +: 3] | r1) >>> 31);
  always_ff @(posedge clk) begin
    r0 <= {4{r3}};
    r1 <= (w4 < i1); r1[0 +: 1] <= ((r1 / 3) ? signed'(r3[27]) : i3);
    case (w0[2:0]) 0: r2 <= ({3{r3[30]}} < (r1 - r1)); 1, 2: r2 <= $countones((w4[i0[1:0] +: 4] % 5)); 3'h1: r2 <= (i2 | w4[1:1]); default: r2 <= (w4 & r2[22]); endcase
    r3 <= $signed(w0[11]); r3[r3[2:0] +: 22] <= (^((-w0)));
  end
  always_comb begin logic [0:0] v; v = f1({1{8'h0}}, (~i4[0:0])); for (int k=0;k<3;k++) if ((r1 << i3[3:0])) v = v + signed'(w4); else v[0] = (8'h0 & r0[i3[1:0] +: 29]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
