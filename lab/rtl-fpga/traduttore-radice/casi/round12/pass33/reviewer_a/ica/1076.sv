module t(input clk, input signed [30:0] i0, input [129:0] i1, input signed [127:0] i2, input [129:0] i3, input [127:0] i4, output [0:0] o0, output signed [127:0] o1, output [127:0] o2, output [94:0] o3, output [0:0] o4, output logic [94:0] c0, output [30:0] qr0, output [129:0] qr1, output [30:0] qr2, output [63:0] qr3);
  logic [30:0] r0;
  logic [129:0] r1;
  logic signed [30:0] r2;
  logic [63:0] r3;
  function automatic [30:0] f0(input signed [30:0] x, input signed [127:0] y); f0 = (x ~^ y); if ((x[29] - x[16:14])) f0 = f0 ^ signed'(x[2:0]); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y[y[5:0] +: 6] & y); endfunction
  function automatic [30:0] f1(input signed [94:0] x, input [30:0] y); f1 = ((x[56:0] * x[7:0]) | (|(x))); endfunction
  assign o0 = r2;
  assign o1 = $unsigned(128'({4{64'h0}}));
  wire signed [0:0] w1 = ((i4[57] ^ 31'sh7fffffff) | (r3 ? r1 : i0[r2[1:0] +: 28]));
  assign o2 = i3[120];
  assign o3 = (r3 || (~(~r1)));
  wire signed [0:0] w3 = (|({i3, i3, r3}));
  assign o4 = (((r2 ^ i3) | (w1 >>> i0[2:0])) - ((r1[i2[5:0] +: 36] == w3) - {w1, r2, w1}));
  always_ff @(posedge clk) begin
    case (i2[3:0]) 0: r0 <= {4{(i1 > 64'sh0)}}; 1, 2: r0 <= 1'((~|(r0))); 3'h7: r0 <= $signed(w3); default: r0 <= (64'sh8000000000000000 << 3); endcase
    case (i4[2:0]) 0: r1 <= {r3, (i0[5:2] | i2), w1}; 1, 2: r1 <= r3; 3'h4: r1 <= {i2}; default: r1 <= (r3 << i4[4:0]); endcase
    case (r0[3:0]) 0: r2 <= ((r2 / 5) | (i0[7:4] & r1)); 1, 2: r2 <= f0({i0[11], r0}, (i4 - w1)); 3'h7: r2 <= (~w3); default: r2 <= r3; endcase
    r3 <= (i4[76] + i1); r3[i1[2:0] +: 57] <= f0((i1 >> i2[6:0]), {i0});
  end
  always_comb begin logic [94:0] v; v = ({1{r1}} >>> 32); for (int k=0;k<2;k++) if ((r1[0:0] >> w3)) v = v + (i3[v[5:0] +: 26] <= r2[13]); else v[35] = (i1[39:0] <= r3); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
