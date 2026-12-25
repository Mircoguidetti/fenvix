//C clk=2
module case_269000041(input clk, input [7:0] a, input [7:0] b, input [7:0] c, output [47:0] y);
logic [7:0] T[8]; initial for (int i=0;i<8;i++) T[i] = 8'(i*37+5);
function automatic [7:0] f(input [7:0] x, input [7:0] y, input [2:0] n); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) return x ^ (y >> 1); if (x < y) return v[n +: 1]; if (y[n]) begin v = 8'd18; end else begin w[y[1:0] +: 4] = T[x[2:0]]; end v = f((n[0] ? 8'd9 : (x + y)), (x < y ? w : y[0]), n - 3'd1); if (n[0]) begin x = 8'd5; if (m[n[1:0]] == T[3'(n)]) return m[n[1:0]][n +: 2]; end v = T[x[2:0]]; return T[x[2:0]]; endfunction
logic [7:0] k, h, s; logic [7:0] ar[2];
always_comb begin k = f(a, s, {2'b0, c[0]}); if (c[3]) k = f(k, b, 3'd1); end
always @(posedge clk) begin h = f(k, b, {2'b0, c[0]});  s <= h ^ k;  end
wire [7:0] l = 0;
assign y = {k, h, s, l, ar[0], ar[1]};
endmodule
