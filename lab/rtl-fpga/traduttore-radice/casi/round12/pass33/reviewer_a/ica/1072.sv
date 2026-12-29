module t(input clk, input signed [39:0] i0, input signed [39:0] i1, input [3:0] i2, input [3:0] i3, input [199:0] i4, output signed [199:0] o0, output signed [7:0] o1, output [3:0] o2, output [7:0] o3, output [199:0] o4, output logic [31:0] c0, output [39:0] qr0, output [7:0] qr1, output [39:0] qr2, output [7:0] qr3);
  logic [39:0] r0;
  logic signed [7:0] r1;
  logic [39:0] r2;
  logic [7:0] r3;
  function automatic signed [39:0] f0(input signed [39:0] x, input signed [39:0] y); f0 = {x}; if ((x[20:0] > x[7:0])) f0 = f0 ^ {4{4'sh0}}; for (int k=0;k<3;k++) f0 = {f0, 1'b0} + (y ^ x); endfunction
  function automatic [3:0] f1(input [31:0] x, input signed [39:0] y); f1 = ($unsigned(y) ~^ (x && x)); endfunction
  assign o0 = signed'(f1((i3 - i4), i4[i2[3:0] +: 26]));
  wire [7:0] w0 = ((8'sh70 << 7) * i4);
  assign o1 = {4{((~&(40'sh0)) >> r0[3:0])}};
  assign o2 = {{200'(r3[6]), (r2[8:0] >>> 31), (8'hff * r3)}, ($signed(r2[9]) + 4'hf), i4};
  wire [3:0] w2 = {4{(r2 || 4'h8)}};
  assign o3 = signed'({{i1, i4[123:41]}, (64'sh0 - i4)});
  wire [31:0] w3 = $unsigned({2{w0}});
  assign o4 = (~i4);
  always_ff @(posedge clk) begin
    r0 <= $countones(40'h0); r0[w3[2:0] +: 31] <= {40'(32'shffffffff), (r0[7] + i2[3])};
    r1 <= (~^(((r1 <<< r2[3:0]) < (r2 && w2))));
    if (8'h80) r2 <= (-(i0 << r1[4:0])); else r2 <= (i1[20:0] ~^ r3[4:0]);
    case (w2) 0: r3 <= (-(i4 | w3)); 1, 2: r3 <= 64'hffffffffffffffff; 3'h4: r3 <= {i1, w0, i3}; default: r3 <= (64'sh8000000000000000 <= w3); endcase
  end
  always_comb begin logic [31:0] v; v = ({4'h0, i3[2:0]} >>> 33); for (int k=0;k<3;k++) if (w2[i0[0:0] +: 2]) v = v + (i2 + i1[28:0]); else v[25] = (i1 <= i0[12:7]); c0 = v; end
  assign qr0 = r0;
  assign qr1 = r1;
  assign qr2 = r2;
  assign qr3 = r3;
endmodule
