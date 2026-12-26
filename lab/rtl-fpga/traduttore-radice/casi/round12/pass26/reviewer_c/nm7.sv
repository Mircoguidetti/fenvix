module nm7(input clk, input struct packed {logic [2:0] a; logic [4:0] b;} i, input enum logic [1:0] {X, Y, Z} e, output struct packed {logic [4:0] b; logic [2:0] a;} o, output union packed {logic [7:0] w; logic [1:0][3:0] n;} u); 
always_ff @(posedge clk) begin o.a <= i.a; o.b <= e == Y ? i.b : o.b + 1; u.n[1] <= i.b[3:0]; u.w[3:0] <= {2'b0, e}; end endmodule
