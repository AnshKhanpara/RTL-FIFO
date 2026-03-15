module fifo_sync
#(parameter DATA_WIDTH = 8,
  parameter DEPTH = 8
)(
    input       clk,
    input       rst,
    input       rd,
    input       wr,
    input       [DATA_WIDTH - 1:0] in_data,
    output      empty_flag,
    output      full_flag,
    output reg  [DATA_WIDTH - 1:0] out_data
);
parameter PNTR_DEPTH = $clog2(DEPTH);

reg [DATA_WIDTH - 1:0] mem [DEPTH - 1:0];

reg [PNTR_DEPTH : 0]rd_pntr;
reg [PNTR_DEPTH : 0]wr_pntr;

always @(posedge clk)
begin 
    if(rst)
    begin 
        rd_pntr  <= 0;
        wr_pntr  <= 0;
        out_data <= 0;
    end
end

always @(posedge clk)
begin 
    if(rd && !empty_flag)
    begin 
        out_data <= mem[rd_pntr[PNTR_DEPTH-1:0]];
        rd_pntr  <= rd_pntr + 1;
    end
end

always @(posedge clk)
begin 
    if(wr && !full_flag)
    begin
        mem[wr_pntr[PNTR_DEPTH-1:0]] <= in_data;
        wr_pntr      <= wr_pntr + 1;
    end
end

assign empty_flag = (wr_pntr == rd_pntr) ;
assign full_flag  = ((wr_pntr[PNTR_DEPTH]!= rd_pntr[PNTR_DEPTH]) && (wr_pntr[PNTR_DEPTH - 1:0] == rd_pntr[PNTR_DEPTH - 1:0]));
endmodule