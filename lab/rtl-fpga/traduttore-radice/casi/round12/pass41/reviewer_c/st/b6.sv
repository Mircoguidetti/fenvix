module b6(input clk, rst_n, input a, b, output logic x, y); logic [1:0] st;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) st[0] <= 0; else st[0] <= a; always_ff @(posedge clk or negedge rst_n) if (!rst_n) st[1] <= 1; else st[1] <= b ^ st[0]; assign {x, y} = st; endmodule
