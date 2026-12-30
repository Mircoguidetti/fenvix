module h2(input clk, input [3:0] sel, input [2:0] st, input [31:0] d, input we, output logic [1023:0] q, output logic [31:0] y);
 logic [1023:0] x, n; logic [1:0] w;
 always_comb begin n = x; w = st[1:0]; if (we) begin n[{sel, 6'd0} +: 32] = d; unique case (st) 0: n[{w, 8'd16} +: 32] = n[{sel, 6'd32} +: 32]; 1: begin for (int i = 0; i < 4; i++) begin if (d[i]) continue; n[i*256 + 32*sel[1:0] +: 32] ^= d; if (d[i+4]) break; w++; end n[{w, 5'd3} +: 9] = '1; end 2, 3: if (sel[0]) n[1023 -: 64] = {n[31:0], n[63:32]}; else begin n[{sel, 6'd0} +: 64] = {2{d}}; end default: n = {n[1022:0], n[1023]}; endcase end y = n[{sel, 6'd0} +: 32] + n[{w, 8'd16} +: 32]; end
 always_ff @(posedge clk) x <= n; assign q = x;
endmodule
