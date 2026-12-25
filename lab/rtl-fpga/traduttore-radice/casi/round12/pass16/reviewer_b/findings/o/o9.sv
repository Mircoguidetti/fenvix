module case_900100009(input clk, input logic [30:0] a0, input logic signed [16:0] a1, input logic signed [15:0] a2, input logic [63:0] a3, output logic signed [30:0] ov0, output logic signed [31:0] ov1, output logic [129:0] ov2, output logic [3:0] ov3, output logic [15:0] ov4);
 task automatic go(output logic signed [30:0] v0, output logic signed [31:0] v1, output logic [129:0] v2, output logic [3:0] v3, output logic [15:0] v4);
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  v4 = a0;
  if ((($signed(3'h0) && a2[(3'(a2)) +: 5]) < (2'h3 >>> (1'((v1)))))) begin
    if (((v3[(3'(v3)) +: 3] * 8'h1) >> (1'((8'h80))))) begin
      v3[3:2] = (v2 ? ((v3 ^ (8'shff & v2)) ~^ a2[(3'(a0)) +: 6]) : 8'hff);
      if ((~ 16'h6c3f)) begin
        v1[29:29] = (v1[(3'(a1)) +: 1] inside {16'h1});
      end else begin
        v4[11:6] = ({(v4 inside {32'h80000000, 2'h1, 4'sh8}), (32'($countones(a2)) >>> (3'((3'h7))))} inside {1'sh1, 8'she, 32'shffffffff});
        v2[105:5] = (- 32'($countones(((3'sh2 & a0) & (v1 << (6'((v3))))))));
        v1[18:15] = (4'h6 + ((~^ (+ v2)) + $signed(32'h1)));
      end
      v1[11:7] = {v2, ($signed((v2 > 1'h0)) ? (a0[(3'(v3)) +: 9] % a1) : ((^ a2) * a3)), v2};
    end
  end else begin
    v2[120:101] = $signed((16'({v1}) ^ 2'h0));
    v0 = $signed(((v1[(3'(v1)) +: 8] && (4'sh8 > 8'h1)) % (+ (a1 && v0))));
    if (a1[(3'(v3)) +: 6]) begin
      v0++;
      if ((v4[(3'(a2)) +: 3] <<< (2'((8'h1))))) begin
        v3[3:1] = (32'($countones(((1'sh0 >>> (2'((v3)))) * (v3 + a1)))) + {3{((8'h0 || 8'hff) ? 3'sh0 : {1{v1}})}});
      end else begin
        v0 = a0[26:26];
        v0[30:11] = {1{4'((~ (+ v1)))}};
      end
    end
  end
  if ((v2[(3'(a1)) +: 7] & ((a0 * v4) <<< (3'((v0)))))) begin
    for (int i0 = 0; i0 < 3; i0++) begin
      if (a3[38:38]) continue;
      case (($signed(32'(i0)) ? v1[28:13] : v0))
        32'h2d7eb6aa: begin
          v3[3:3] = 32'(i0);
          v4 = (a2[9:1] + (v3 ~^ 32'(i0)));
        end
        default: begin
          v4[6:0] = (a1[16:11] - ((a3[(3'(v3)) +: 6] ? (~ v0) : v1[21:8]) & 4'h8));
        end
      endcase
      v4[12:3] = (((~| {v3, 16'h8000}) ? ((a1 ? a3 : 1'sh1) < $signed(v1)) : ((32'(i0) ~^ 32'(i0)) ? 16'(v1) : {1{32'(i0)}})) | (v4 ? $signed((a3 < 1'h1)) : 32'(i0)));
    end
    {v1, v4} = {a3};
  end
  if ((a2[(3'(v0)) +: 6] / ((! a2) < (a1 & a0)))) begin
    v1 = v3;
  end
  v1 = (((~| (a0 & a2)) * 32'($countones({a0, v4}))) | (a1 / v1[(3'(v0)) +: 7]));
 endtask
 logic signed [30:0] v0; logic signed [31:0] v1; logic [129:0] v2; logic [3:0] v3; logic [15:0] v4;
 always_comb begin go(v0, v1, v2, v3, v4); ov0 = v0; ov1 = v1; ov2 = v2; ov3 = v3; ov4 = v4; end
endmodule

