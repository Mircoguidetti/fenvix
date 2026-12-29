module t(input clk, input [3:0] i0, input [199:0] i1, input [199:0] i2, input signed [7:0] i3, input [3:0] i4, output signed [39:0] o0, output [31:0] o1, output [39:0] o2, output signed [39:0] o3, output [3:0] o4, output logic [39:0] c0, output [7:0] qr0, output [31:0] qr1, output [7:0] qr2, output [7:0] qr3);
  logic [7:0] r0;
  logic signed [31:0] r1;
  logic [7:0] r2;
  logic [7:0] r3;
  function automatic [31:0] f0(input signed [7:0] x, input signed [199:0] y); f0 = (~(y - y[113])); endfunction
  function automatic [7:0] f1(input signed [39:0] x, input signed [39:0] y); f1 = (~(x[22:15] ? 32'h0 : y)); endfunction
  assign o0 = (i3[0] ^ ((r0 >>> 1) ~^ r3[5:0]));
  wire [39:0] w0 = {(i0[1] ? i2 : i0), (i1 || i3), r0};
  assign o1 = ((|((r2 >> 1))) % 10);
  wire [31:0] w1 = i2[79];
  assign o2 = $unsigned($countones((32'shffffffff % 4)));
  assign o3 = (($unsigned(i2) >> 31) >>> i0);
  wire [3:0] w3 = ($signed(i1[175:0]) | $countones(r3));
  assign o4 = 40'hffffffffff;
  wire [7:0] w4 = 200'((8'h8f || w0));
  always_ff @(posedge clk) begin
    r0 <= f0(i0[3], r1); r0[r3[1:0] +: 2] <= {3{(40'h13d18ac674 - i3)}};
    r1 <= (f1((i1[60:0] / 7), (-4'sha)) << r0[6:0]);
    r2 <= (-r2[3:3]); r2[0 +: 8] <= (~(w4[7:0] >>> 3));
    case (r1[4:0]) 0: r3 <= ((|(r0)) + (4'h8 >= i2)); 1, 2: r3 <= (~{2{i3[1:0]}}); 3'sh0: r3 <= (r0 * i4[2:0]); default: r3 <= (w3 ^ i1); endcase
  end
  always_comb begin logic [39:0] v; v = ({4{4'hf}} % 4); for (int k=0;k<3;k++) if (r3) v = v + {r3[w3[1:0] +: 3]}; else v[15] = (r0 ~^ i0); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
