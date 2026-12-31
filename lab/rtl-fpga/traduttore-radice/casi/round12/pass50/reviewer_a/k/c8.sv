module t(input clk, rst_n, input [3:0] a, output logic [3:0] q);
 typedef enum {A,B} e; e m; real x; logic [1:0] st [2];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n || st[0]==3) begin q<='0; st[0]<=0; st[1]<=0; end else if (st[1][0]) q<=a; else begin st[0]<=st[0]+1; st[1]<=a[1:0]; end
endmodule
