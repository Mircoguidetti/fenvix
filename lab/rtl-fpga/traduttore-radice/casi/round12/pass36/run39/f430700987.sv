module case_430700987(input clk, input logic signed [95:0] a0, input logic signed [63:0] a1, input logic [30:0] a2, input logic signed [95:0] a3, output logic [16:0] ov0, output logic [62:0] ov1, output logic [6:0] ov2, output logic signed [3:0] ov3);
 logic [16:0] v0; logic [62:0] v1; logic [6:0] v2; logic signed [3:0] v3;
 always_comb begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  {v3, v0} = (((~ (a0 - 2'h1)) - 33'((v3 > v0))) || 32'($countones(((2'sh2 >>> (6'((v2)))) | a0[60:12]))));
  for (int i0 = 3; i0 >= 0; i0--) begin
    if ($signed((32'(i0) ^ 1'sh1))) continue;
    {v2, v3} = ($unsigned((3'h4 ^ ((~^ 8'h80) < (32'(i0) * a3)))) inside {16'h0, 4'sh8, 4'h8});
    if (32'($countones(($unsigned(8'sh1) - (+ 3'h4))))) begin
      v1[54:40] = {1{32'(i0)}};
      v0 = (~ 32'($countones(32'(i0))));
      v1[43:13] = ((a2 % (($signed(a0) >> (5'((32'(i0))))) | 2'sh1)) * (v1 >> (4'((2'h2)))));
    end else begin
      {v0, v2} = v3;
      v1++;
    end
    case (32'(i0))
      (4'hf ~^ a0), {3{a3}}: begin
        if ((! ((v1 % (v3 | 2'sh1)) ? (32'(i0) % (a1 | 2'sh1)) : v1[{3'(v1)} +: 1]))) begin
          v0[12:9] = ((16'h8000 >= {(a3 * 3'h7), $unsigned(32'(i0))}) ? (32'(i0) % (4'shf | 2'sh1)) : {{2{a0[61:47]}}, (32'h80000000 ? v1[{3'(a3)} +: 4] : $signed(v1)), 32'(i0)});
          v0[15:15] = (32'(i0) * $unsigned(3'h1));
        end else begin
          v2[6:1] = a2;
        end
        v1[46:27] = ((3'($signed(a0)) * (& v1)) >>> (3'((32'(i0)))));
        v1 -= a1;
      end
      default: begin
        if ($unsigned({(v1 ~^ 8'h80), (a1 < 32'(i0)), (- a2)})) begin
          v0[16:16] = v1;
        end else begin
          v3 = $unsigned({3{v0[8:1]}});
          v1[34:12] = a0[95:52];
          v0[14:10] = (((32'($countones(v0)) == {1{a3}}) ^ ((3'h1 ? 32'(i0) : v2) !== {a3, a1, v3})) & (~ (32'(i0) >>> (2'((3'h4))))));
        end
      end
    endcase
  end
  if ((((v3 ^ 1'h0) ^ 32'($countones(a3))) < $signed((a2 & v3)))) begin
    if (v0[16:2]) begin
      v2[5:4] = a2[{3'(a3)} +: 5];
    end else begin
      v2 <<= (a2[{3'(v1)} +: 2] - a1);
    end
    v0[12:3] = ((($unsigned((v2 & 16'ha6ab)) inside {2'sh2, 3'sh1, 16'shffff}) ^ (~^ (- v2))) ? (((3'h1 * v0) ? (a3 || v1) : v1) ? ((v3 <<< (5'((v3)))) | (v1 ? 3'h0 : a3)) : v3) : 32'h1);
  end
  v0[15:14] = (((- a0) & ($unsigned((16'h0 - a3)) inside {32'hffffffff, 32'sh38f0366a})) & a1[{3'(v1)} +: 8]);
  ov0 = v0; ov1 = v1; ov2 = v2; ov3 = v3;
 end
endmodule
