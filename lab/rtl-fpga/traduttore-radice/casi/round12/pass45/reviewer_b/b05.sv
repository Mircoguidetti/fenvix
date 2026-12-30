module b05 #(parameter int E=8, M=23, I=16)(input clk, input [31:0] f, input [I-1:0] n, input [1:0] rm, output logic signed [I-1:0] fi, output logic [31:0] itf, output logic nx);
 logic signed [9:0] ex; logic [55:0] sh; logic g, st, inc; logic [I:0] mg; logic [I-1:0] a; logic [4:0] lz; logic [I-1:0] nn;
 always_comb begin ex = $signed({2'b0, f[30:23]}) - 10'sd127; sh = ex < -1 ? {55'd0, |f[30:0]} : ex > I ? '1 : {31'd0, 1'b1, f[22:0], 1'b0} << (ex + 1); if (ex >= -1 && ex <= I) sh = {32'd0, 1'b1, f[22:0]} <<< (ex + 1);
  mg = sh[24 +: I+1]; g = sh[23]; st = |sh[22:0]; unique case (rm) 0: inc = g & (st | mg[0]); 1: inc = 0; 2: inc = f[31] & (g | st); 3: inc = ~f[31] & (g | st); endcase mg += inc; nx = g | st;
  fi = f[31] ? (mg > 17'h8000 ? 16'h8000 : -mg[15:0]) : (mg > 17'h7fff ? 16'h7fff : mg[15:0]); end
 always_comb begin a = n[I-1] ? -n : n; lz = I; for (int i = 0; i < I; i++) if (a[I-1-i]) begin lz = i; break; end nn = a << lz; itf = a == 0 ? 0 : {n[I-1], 8'(127 + I - 1 - lz), nn[I-2:0], 8'b0}; end
endmodule
