//C clk=2 rn
module case_971100056(input clk, rn, input [7:0] a, b, input [3:0] c, input e, output [7:0] o0, output [7:0] o1, output [15:0] o2, output [7:0] o3, output [7:0] o4, output [15:0] o5, output [7:0] p0, output [3:0] p1);
logic [7:0] r0;
logic [7:0] r1;
logic [15:0] r2;
logic [7:0] n0;
logic [7:0] n1;
logic [15:0] n2;
logic [7:0] t0;
logic [15:0] t1;
logic [7:0] m0 [0:3];
logic [3:0] m1 [0:7];
function automatic [7:0] fn(input [7:0] x, input [3:0] y); fn = x; for (int q = 0; q < 4; q++) begin if (y[q]) fn = fn ^ (x >> q); if (fn[7]) return fn; end endfunction
assign o0 = r0;
assign o1 = r1;
assign o2 = r2;
assign o3 = n0;
assign o4 = n1;
assign o5 = n2;
assign p0 = m0[a[1:0]]; assign p1 = m1[a[2:0]];
always @(negedge clk) begin t1 = n0; if ((r1 < fn(m1[c[1:0]], c))) begin m1[a[2:0]] <= r2; m1[c[1:0]] <= 4'd8; end r1 <= {r2, n0}; t1[c[1:0]] = fn(n0, c); end
always @* begin  if (e) begin n2 = ({b, c[1:0]} ^ r1); end n2[12:7] = (((r1 ^ m0[2][c]) != r0) ? (fn(n0[5:2], c) + ((fn(8'd54, c) > {8'd166, n0}) ? r1[c[1:0]] : 6'd53)) : r1); n2[7:1] = (m1[a[2:0]] * fn((b * r2[2:0]), c)); end
always @(posedge clk) begin  case (c[1:0]) 2'd0: begin for (int idx = 0; idx < 2; idx++) begin  if (b[3]) begin m0[a[2:0]][2:1] <= b; r2 <= ((r2 ^ (m0[a[2:0]] - r0[4:3])) ^ n2); end end end 2'd1: begin for (int idx = 0; idx < 3; idx++) begin r2[idx] <= b[6:1]; if (((a[c] ^ n2) < n2[c])) continue; end end default: begin for (int idx = 0; idx < 3; idx++) begin  if (e) break; end end endcase for (int idx = 0; idx < 2; idx++) begin m0[(idx+0)%4] <= 8'd47; m0[a[2:0]][7:3] <= (((c[1:0] - n1) - (n2 * c[1:0])) + ((a[6:5] + n1) + n0));  end for (int idx = 0; idx < 5; idx++) begin if (((c[1:0] & n0) == (r0 * n0[5:1]))) continue; if (((m1[c[1:0]][3:1] + r0) == n0[c])) begin m0[2] <= (r2[a[2:0]] * {r2[9:7], 8'd180}); r2[1] <= (m0[3] << 1); end if ((n2 > (8'd231 | r2))) begin m0[2][7:3] <= (b[3:0] * {5'd13, 5'd30}); end end end
always_comb begin n1 = b; if ((8'd69 > (e * r2[c[1:0]]))) begin if (a[0]) begin n1 = fn(((8'd153 - 8'd143) & (n0[2:1] << 3)), c); n1 = {r1, r1[4:0]}; end else begin n1[c[0]*4 +: 4] = (fn((r2[6:1] + b[a[2:0]]), c) + (b[3] ? {e, m1[c[1:0]]} : (n0 & r1))); n1 = (m1[1] | (b & {8'd45, n0[c[1:0]]})); end n1 = ((r0[a[2:0]] >> c[1:0]) | ((c == 4'd3 ? m0[c[1:0]] : b[4:2]) ^ fn(r1, c))); end end
assign n0 = (r1 - r0);
endmodule

