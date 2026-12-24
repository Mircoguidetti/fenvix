//C clk=2 rn
module case_971000010(input clk, rn, input [7:0] a, b, input [3:0] c, input e, output [7:0] o0, output [7:0] o1, output [15:0] o2, output [7:0] o3, output [7:0] o4, output [15:0] o5, output [7:0] p0, output [3:0] p1);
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
always_comb begin n2 = ((((((m0[c[1:0]] - r0[4:3]) >= (8'd82 | e)) ? r2 : r1) != (b >> 3)) ? (r1[7:2] ^ b) : (n1[3:0] + r2)) ^ n1); n2 = ((fn(c, c) != (r0 << c)) ? c : (b[a[2:0]] - (m1[a[2:0]][3:2] << c[1:0]))); end
always @* begin  if (((8'd231 + n0) > {m0[1][a[2:0]], r0})) begin n0 = (m0[c[1:0]][c[1:0]] * (m1[c[1:0]] - 8'd134)); n0 = (((m1[5] ^ r1[c]) - (r0 ^ b)) & (a | m1[5])); end else begin if ((fn(n0, c) > m1[3])) begin n0[c[0]*4 +: 4] = fn(((r2 & m0[a[2:0]][6:1]) ^ (c[3:0] ^ b)), c); if (((b[5:3] * r2) < (m0[c[1:0]][6:5] - a))) begin n0 = (((r0[7:5] >> c[1:0]) & (b & m1[a[2:0]])) * r0[1:0]); end end else begin n0[c[1:0]] = (b + ((r2[c[1:0]] ^ r1) << c)); end n0[c[1:0]] = (((1'd1 | r0[a[2:0]]) - (((m1[c[1:0]] + n0) != (((m1[6] - m1[c[1:0]]) >= a) ? r1[4:3] : r2[9:4])) ? 1'd1 : r0[a[2:0]])) ^ (c[2:0] | r2[7:3])); end n0 = ({e, a} >> c); if (b[3]) begin n0 = m1[a[2:0]][3:2]; n0 = 8'd170; end end
always_comb begin n1 = (e ? fn((r2 * r1), c) : ((m0[c[1:0]] * r0) - (a[0] ? a : r1[4:1]))); if ((8'd7 == r0[1:0])) begin n1[c[0]*4 +: 4] = n1; end else begin n1[4:1] = 4'd5; end for (int idx = 0; idx < 2; idx++) begin  if (((n1 + r1[3:0]) >= (a | c[3:1]))) continue; end end
always @(posedge clk or negedge rn) if (!rn) begin r0 <= 0; r1 <= 0; r2 <= 0; end else begin  m0[c[1:0]][c[1:0]] = ({1'd0, e} + ((m0[1] - n0) + (1'd0 * r2))); if (((r1 * r0) == (n1 | n2))) begin m1[7] <= ({c[c[1:0]], n0[a[2:0]]} + (4'd7 | (c == 4'd3 ? e : r0))); for (int idx = 0; idx < 3; idx++) begin if (e) break; r1[idx] <= {1'd0, n1}; end end else begin case (a[3:2]) 2'd2: begin for (int idx = 0; idx < 2; idx++) begin  r2 <= c; r1[idx] <= r0[c]; end end 2'd0: begin if (e) begin m0[c[1:0]] = (((m0[a[2:0]][1:0] ^ m1[1]) + (e ? 8'd134 : r0[2:1])) | n0); end else begin m0[1] = (c[1] ? ({n0[2:1], n2} ^ fn(n1, c)) : ((8'd104 * n2[11:9]) >> 3)); r0[2:0] <= (((fn(a, c) > ((b[c[1:0]] >= n2[12:10]) ? a[c[1:0]] : r0)) ? n0 : e) + c); end end default: begin if (b[3]) begin m1[5] <= ((((r0[3:1] & c) >= (a - e)) ? (4'd3 ^ 4'd3) : m1[0]) & e); end else begin m1[c[1:0]] <= (b[4:3] - r1[5:0]); m0[a[2:0]] = (((a[c[1:0]] - r2) - r1) ^ ((b[c] | n2) << c)); end end endcase m0[a[2:0]][c[0]*4 +: 4] = r0; end r0[3:1] <= ((b[c[1:0]] & {a, n1}) * ((b + r1[c[1:0]]) << 3)); r1[4:0] <= {r0[6:4], r2}; end
endmodule

