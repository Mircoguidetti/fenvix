module case_400700675(input clk, input logic signed [0:0] a0, input logic [4:0] a1, input logic signed [11:0] a2, input logic [3:0] a3, output logic signed [1:0] ov0, output logic [31:0] ov1, output logic [32:0] ov2);
 logic signed [1:0] v0; logic [31:0] v1; logic [32:0] v2;
 always_comb begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v0 = (+ (~ 3'((v2 - a2))));
  for (int i0 = 0; i0 < 4; i0++) begin
    if ($signed(a2)) begin
      v2[28:25] = ((((- 32'(i0)) >>> (2'((32'(i0))))) << (5'((16'sh7f21)))) * $signed(v2[{3'(v1)} +: 8]));
      if (($signed(3'sh7) || ((32'(i0) <<< (2'((a2)))) / ((v1 * 32'(i0)) | 2'sh1)))) begin
        v0 = ((~ (- (a1 + 3'sh1))) % (v0 | 2'sh1));
        v2 = (({2{($unsigned(v0) inside {16'hffff, 2'h2, 32'hffffffff})}} ? ((- 3'sh3) ? 3'h4 : 16'h5eff) : ((a3 ^ 32'(i0)) ? $unsigned(a2) : 1'sh1)) - a0);
        v1[19:18] = {2{(8'({1{a3}}) ^ (8'(32'(i0)) & (a0 >>> (3'((v0))))))}};
      end else begin
        v1[10:9] = 32'($countones((($signed(32'(i0)) | a0) | a0)));
        v2 = (a0 / (v2 | 2'sh1));
      end
      v1[31:31] = ((($signed(1'h1) * 32'($countones(v2))) * v2[{3'(a1)} +: 1]) >>> (4'((a1))));
    end
    v2--;
    {v0, v1} = ($signed(((2'h1 < 32'(i0)) >>> (2'((2'h2))))) >> (6'((a2))));
  end
  case ((a2 * a2))
    (v1 < a0), (a0 * a2): begin
      v1[9:9] = {(((a3 < a3) | $unsigned(a3)) ^ (v0 * (8'h5c >>> (2'((a3))))))};
      if ((((v2 >= a1) % (32'($countones(a1)) | 2'sh1)) ^ ((a2 < 32'h1) % ((a3 && a1) | 2'sh1)))) begin
        if ((a1 & ((2'sh3 * v2) - (32'sh0 & 4'h0)))) begin
          v1 = (& 9'(((v0 >> (5'((a0)))) % ((a2 ? a2 : v1) | 2'sh1))));
        end else begin
          v0[0:0] = v2[{3'(v0)} +: 5];
          v0[1:0] = (a0 ^ ((a3 ~^ (v0 ? 3'h3 : 32'sh0)) % (({4'hf, 16'h3453, 4'sh0} | (a0 ? 32'sh0 : 32'hffffffff)) | 2'sh1)));
          v0 = (a1 || {2{v0}});
        end
        v0[1:1] = $signed((a2[8:8] * (a0 === (~& a2))));
        v2 = a3;
      end
      if (v2[{3'(v1)} +: 3]) begin
        v2 = ((((v2 >>> (2'((v1)))) ? (a2 * a2) : v2) * 16'hffff) && (v1 ? $signed((~ a2)) : 1'(4'sha)));
        if (((8'shff & 32'($countones(a0))) ~^ ({a0, v0} >>> (1'((v2)))))) begin
          v1[17:10] = ((a0 ? (2'h0 ? (v2 + a1) : 32'($countones(a2))) : (a2 * (a3 && v2))) >>> (1'((v2))));
          v2[16:11] = ((v0 + (a0 > (~ v0))) + (4'h8 >>> (2'((a2)))));
        end else begin
          v2 = (~ {((~ 4'h1) & a2)});
        end
      end
    end
    default: begin
      v2[30:26] = a1;
      if (32'($countones(((a3 >= 32'h5ee99972) & $signed(v1))))) begin
        if (((a2 + a2) ^ ((v0 + v1) + $signed(a2)))) begin
          v1[24:2] = a3;
        end else begin
          v2++;
        end
        {v0, v1} = (v0[1:0] >>> (3'((8'sh0))));
      end else begin
        v0[1:0] = (1'sh1 + (v2 || ((a3 ~^ v2) + (a2 ~^ a2))));
      end
      {v2, v0} = ((+ 3'sh4) * a1);
    end
  endcase
  ov0 = v0; ov1 = v1; ov2 = v2;
 end
endmodule
