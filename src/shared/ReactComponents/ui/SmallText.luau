local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Packages.React)

local e = React.createElement
local SmallText = function(props)
	local children = props.children or {}
	children.UITextSizeConstraint = e("UITextSizeConstraint", {
		MaxTextSize = props.MaxTextSize or props.TextSize or 18,
		MinTextSize = props.MinTextSize or props.TextSize or 18,
	})
	children._UIStroke = e("UIStroke", {
		Thickness = props.Thickness or 2,
		Transparency = props.TextStrokeTransparency or 0,
		Color = props.TextStrokeColor3 or Color3.new(),
	})
	return e("TextLabel", {
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.XY,
		BackgroundTransparency = props.BackgroundTransparency or 1,
		BackgroundColor3 = props.BackgroundColor3,
		TextColor3 = props.TextColor3 or Color3.new(1, 1, 1),
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left,
		TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Bottom,
		TextTransparency = props.TextTransparency or 0,
		TextTruncate = props.TextTruncate,
		Text = props.Text,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		TextWrapped = props.TextWrapped,
		Size = props.Size,
		TextScaled = props.TextScaled,
		Font = props.Font or "FredokaOne",
		-- Font = props.Font or Enum.Font.SpecialElite,
		LayoutOrder = props.LayoutOrder,
		Rotation = props.Rotation,
		ZIndex = props.ZIndex,
		RichText = props.RichText,
		ref = props.OnMount,
		Active = props.Active,
		ClipsDescendants = props.ClipsDescendants,
		Visible = props.Visible,
	}, children)
end
return SmallText
