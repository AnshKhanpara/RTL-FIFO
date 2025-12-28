module ASYN_FIFO #(
parameter DATA_WIDTH = 8,
parameter ADDR_WIDTH = 4  // DEPTH of the memory will be 2^ADDR_WIDTH
)(
// write signals
input wr_clk,
input wr_resetn, //active low reset
input wr_en,
input [DATA_WIDTH-1:0] wr_data,
output  full,

//read signals
input rd_clk,
input rd_resetn, //active low reset
input rd_en,
output reg[DATA_WIDTH-1:0] rd_data,
output  empty
);

localparam DEPTH = 1 << ADDR_WIDTH; // one is left shifted by ADDR_WIDTH like it will also (1<<4 == 10000)

reg [DATA_WIDTH - 1: 0] mem [DEPTH - 1:0];

reg [ADDR_WIDTH:0] wr_pnt; // write pointer , we have also included the wrap condition by assigning n bits and not n-1 bits
reg [ADDR_WIDTH : 0] rd_pnt; // read pointer

wire [ADDR_WIDTH:0] wr_pnt_grey; // grey write pointer
wire [ADDR_WIDTH : 0] rd_pnt_grey; // grey read pointer

/// binary to grey
assign wr_pnt_grey = wr_pnt ^ (wr_pnt >> 1);
assign rd_pnt_grey = rd_pnt ^ (rd_pnt >> 1);


reg [ADDR_WIDTH:0] wr_pnt_grey_s1 ,wr_pnt_grey_s2 ; // grey write pointer for 2 ff
reg [ADDR_WIDTH : 0] rd_pnt_grey_s1 , rd_pnt_grey_s2; // grey read pointer for 2 ff

//write
always @(posedge wr_clk or negedge wr_resetn)
begin 
    if(!wr_resetn)
    begin 
        wr_pnt <= 0;
    end
    
    else if(wr_en && !full)
    begin 
        wr_pnt <= wr_pnt + 1;
        mem[wr_pnt[ADDR_WIDTH-1:0]] <= wr_data;
    end
end

//read
always @(posedge rd_clk or negedge rd_resetn)
begin 
    if(!rd_resetn)
    begin 
        rd_pnt <= 0;
        rd_data <= 0;
    end
    
    else if(rd_en && !empty)
    begin 
        rd_pnt <= rd_pnt + 1;
        rd_data <= mem[rd_pnt[ADDR_WIDTH-1:0]];
    end
end

// cross domain 
always @(posedge rd_clk or negedge rd_resetn)
begin 
    if(!rd_resetn)
    begin 
        wr_pnt_grey_s1 <= 0;
        wr_pnt_grey_s2 <= 0;
    end
    else 
    begin 
        wr_pnt_grey_s1 <= wr_pnt_grey;
        wr_pnt_grey_s2 <= wr_pnt_grey_s1;
    end
end

always @(posedge wr_clk or negedge wr_resetn)
begin 
    if(!wr_resetn)
    begin 
        rd_pnt_grey_s1 <= 0;
        rd_pnt_grey_s2 <= 0;
    end
    else 
    begin 
        rd_pnt_grey_s1 <= rd_pnt_grey;
        rd_pnt_grey_s2 <= rd_pnt_grey_s1;
    end
end

/// assigning empty and the full flag
wire [ADDR_WIDTH : 0] rd_pnt_grey_next;
wire [ADDR_WIDTH : 0] wr_pnt_grey_next;
wire [ADDR_WIDTH : 0] inverted_rd_pnt_grey;

//(rd_pnt + (rd_en && !empty) is like rd_pnt's next position we use this bcz we want to predict
assign rd_pnt_grey_next = (rd_pnt + (rd_en & !empty)) ^ ((rd_pnt + (rd_en & !empty))>>1);
assign wr_pnt_grey_next = (wr_pnt + (wr_en & !full)) ^ ((wr_pnt + (wr_en & !full))>>1);

assign inverted_rd_pnt_grey = {~rd_pnt_grey_s2[ADDR_WIDTH:ADDR_WIDTH-1],rd_pnt_grey_s2[ADDR_WIDTH-2:0]};

assign empty = (rd_pnt_grey_next == wr_pnt_grey_s2);
 
assign full = (wr_pnt_grey_next == inverted_rd_pnt_grey);
endmodule