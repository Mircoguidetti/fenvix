module t(input clk, input signed [0:0] i0, input signed [12:0] i1, input [12:0] i2, input signed [2:0] i3, input signed [7:0] i4, output signed [0:0] o0, output [7:0] o1, output [2:0] o2, output signed [0:0] o3, output [0:0] o4, output logic [2:0] c0, output [0:0] qr0, output [12:0] qr1, output [12:0] qr2, output [2:0] qr3);
  logic signed [0:0] r0;
  logic [12:0] r1;
  logic [12:0] r2;
  logic [2:0] r3;
  function automatic [31:0] f0(input signed [2:0] x, input [0:0] y); f0 = (x || y); if ((x != x)) f0 = f0 ^ (~^(y)); for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (x + y); endfunction
  function automatic [2:0] f1(input signed [2:0] x, input signed [2:0] y); f1 = (1'(y[0:0]) == 3'(x)); endfunction
  assign o0 = ({(r3[i2[0:0] +: 2] ? r2[5:0] : r2)} >> 3);
  wire signed [31:0] w0 = ((r2[0:0] * i3[0]) / 7);
  assign o1 = (~3'((r0 % 10)));
  assign o2 = (((~3'sh0) | (i4 <= r3)) | $unsigned((r2 & i1)));
  wire [31:0] w2 = {(r1 + i0)};
  assign o3 = i1;
  assign o4 = $signed((^((~^(8'sh0)))));
  wire [12:0] w4 = $signed((3'h3 <= r0));
  always_ff @(posedge clk) begin
    case (r2[6:0]) 0: r0 <= r2; 1, 2: r0 <= ({i1} + i4); 3'h0: r0 <= {1{w2}}; default: r0 <= {r1[0:0], 1'h0, i2}; endcase
    r1 <= (((i2 > r1) != {2{r1}}) ? i2 : (~$signed(r2)));
    r2 <= (r2 - r0); r2[r2[1:0] +: 9] <= (&($signed(w2[25:3])));
    r3 <= (~w2[i4[2:0] +: 21]); r3[i3[0:0] +: 2] <= (i0 ~^ r3[0]);
  end
  always_comb begin logic [2:0] v; v = (3'(i2) - (-r2[12:0])); for (int k=0;k<2;k++) if ((i4[4] % 3)) v = v + (i1[0:0] || r2[3]); else v[0] = 13'(32'hffffffff); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
