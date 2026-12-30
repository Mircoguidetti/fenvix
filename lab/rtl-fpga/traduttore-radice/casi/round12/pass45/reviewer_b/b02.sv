module b02(input clk, input [5:0] a, input [2:0] b, input [31:0] d, input e, f, output logic [31:0] y, output logic [255:0] z);
 typedef struct packed {logic [3:0][31:0] l; logic [63:0] m; logic v; logic [62:0] r;} t; t s [3]; t st [3]; int k;
 always_comb begin s = st; k = 0; case (b) 0, 1: begin s[b].l[a[1:0]] = d; s[2].m[a -: 1] = 1; end 2: s[a[0]].l[1][7:0] = s[0].l[2][15:8]; 3: begin s[1] = '0; s[1].l[2] = d; if (e) s[1].l[2][3 +: 4] = s[1].l[2][7:4] + 1; end 4: for (int i = 0; i < 3; i++) begin if (i == a[1:0]) break; s[i].l[i] = s[(i+1)%3].l[3] - d; k++; end default: begin s[a[0]].v = f; s[a[0]].r[0 +: 32] = s[a[0]].v ? s[0].r[31 -: 32] : d; end endcase if (e) s[k].l[k] |= s[2].l[k]; end
 always_ff @(posedge clk) begin st <= s; y <= s[a[1:0] == 3 ? 0 : a[1:0]].l[b[1:0]]; end assign z = st[0] ^ st[1] ^ st[2];
endmodule
