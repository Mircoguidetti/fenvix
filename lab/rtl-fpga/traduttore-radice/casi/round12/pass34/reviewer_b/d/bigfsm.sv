module t(input logic clk, rst_n, input logic [3:0] cmd, input logic ack, tmo, output logic [4:0] st, output logic cs, ras, cas, we, output logic [9:0] rc);
 localparam logic [4:0] I=5'b1, A=5'b10, R=5'b100, W=5'b1000, P=5'b10000; logic [4:0] n; logic [3:0] t; 
 always_comb begin n = st; {cs,ras,cas,we} = 4'b1111; priority case (1'b1) st[0]: if (rc[9]) n = P; else if (cmd[0]) n = A; st[1]: begin {cs,ras} = 0; if (t == 3) n = cmd[1] ? W : R; end st[2]: begin {cs,cas} = 0; if (ack) n = I; else if (tmo) n = P; end st[3]: begin {cs,cas,we} = 0; if (ack | tmo) n = I; end st[4]: begin {cs,ras,we} = 0; if (&t[2:0]) n = I; end endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= I; t <= 0; rc <= 0; end else begin st <= n; t <= st != n ? 0 : t + 1; rc <= (st[4] && n[0]) ? 0 : rc[9] ? rc : rc + 1; end
endmodule
