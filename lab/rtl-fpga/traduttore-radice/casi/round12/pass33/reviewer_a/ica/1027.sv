module t(input clk, input [0:0] i0, input [31:0] i1, input signed [12:0] i2, input [31:0] i3, input [12:0] i4, output [7:0] o0, output signed [12:0] o1, output signed [31:0] o2, output signed [0:0] o3, output [2:0] o4, output logic [2:0] c0, output [31:0] qr0, output [31:0] qr1, output [0:0] qr2, output [31:0] qr3);
  logic [31:0] r0;
  logic [31:0] r1;
  logic [0:0] r2;
  logic [31:0] r3;
  function automatic [0:0] f0(input signed [7:0] x, input [7:0] y); f0 = 1'((y & 32'sh80000000)); endfunction
  function automatic signed [2:0] f1(input [0:0] x, input [0:0] y); f1 = {13'h1000, y, 3'h1}; if ((x ~^ 1'sh0)) f1 = f1 ^ 32'h0; for (int k=0;k<3;k++) f1 = {f1, 1'b0} + x; endfunction
  assign o0 = signed'(i0);
  wire [31:0] w0 = ((3'h1 != r1) ^ 13'(r2));
  assign o1 = $signed($signed((r2 < i4[i2[2:0] +: 6])));
  wire signed [31:0] w1 = ((~r2) >>> 64);
  assign o2 = (({i3, r0[16:1]} ^ {i2[7], r3, i1[3:0]}) << 32);
  assign o3 = $unsigned(($countones(i4[r3[2:0] +: 5]) ~^ (i4 - r3)));
  assign o4 = (((i0 % 5) >>> 32) % 10);
  always_ff @(posedge clk) begin
    r0 <= (3'sh0 + {(r2 - i3), i3, (32'h80000000 >= i3)});
    case (r2) 0: r1 <= i1; 1, 2: r1 <= ($unsigned(r2) <<< w1[4:0]); 3'h4: r1 <= {i0}; default: r1 <= (r1 ? r2 : i2[3]); endcase
    if ({1{r2}}) r2 <= {(i4[r2 +: 10] * r1[15:0]), (i3 - i3), (i0 + i0)}; else r2 <= $countones(r0);
    r3 <= 3'($signed((r2 << 7)));
  end
  always_comb begin logic [2:0] v; v = ((i1 >= i2[4:0]) + $unsigned(r0)); for (int k=0;k<5;k++) if ((-13'h1)) v = v + i3; else v[2] = (r0[25] / 7); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
