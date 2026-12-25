//--- n1
module t(input clk, input go, output logic [3:0] y); logic [3:0] st = 4'd2; logic [3:0] nx = 4'd7; logic en = 1; always @(posedge clk) if (go) st <= nx; always @(st or en) nx = st + en; assign y = nx; endmodule
//--- n2
module t(input clk, input go, output logic [3:0] y); logic [3:0] st = 4'd2; logic [3:0] nx = 4'd7; always @(posedge clk) if (go) st <= nx; always_comb nx = st + 1; assign y = nx; endmodule
//--- n3
module t(input clk, input go, output logic [3:0] y); logic [3:0] st, nx; initial begin st = 2; nx = 7; end always @(posedge clk) if (go) st <= nx; always @* nx = st + 1; assign y = nx; endmodule
//--- n4
module t(input clk, input go, output logic [3:0] y); logic [3:0] st = 2; logic wr = 1; logic [3:0] c = 0; always @(posedge clk) begin if (go) st <= st + 1; if (wr) c <= c + 1; end always @* wr = st == 5; assign y = c; endmodule
//--- n5
module t(input clk, input go, output logic [3:0] y); logic [3:0] st = 2; logic wr = 1; logic [3:0] c = 0; always @(posedge clk) begin if (go) st <= st + 1; if (wr) c <= c + 1; end always @* begin wr = 0; case (st) 5: wr = go; default: ; endcase end assign y = c; endmodule
